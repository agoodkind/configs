from __future__ import annotations

import base64
import importlib.util
import sys
from email.message import EmailMessage
from pathlib import Path
from unittest.mock import Mock

import apt_pkg
import pytest
import send_email


@pytest.fixture(autouse=True)
def report_history(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    monkeypatch.setattr(send_email, "REPORT_STATE", tmp_path / "report.json")


@pytest.fixture
def result() -> send_email.PluginResult:
    return send_email.PluginResult(
        plugin_api="1.0",
        hostname="Vault",
        success=True,
        result="All upgrades installed",
        packages_upgraded=["curl"],
        packages_kept_back=[],
        packages_removed=[],
        packages_kept_installed=[],
        reboot_required=False,
        log_dpkg="Unpacking unrelated (999) over (998)",
        log_unattended_upgrades="complete log",
    )


def payload(message: EmailMessage) -> send_email.ReportMessage:
    assert message.get_content_type() == "application/vnd.send-email+json"
    body = message.get_payload(decode=True)
    assert isinstance(body, bytes)
    return send_email.ReportMessage.model_validate_json(body)


@pytest.mark.parametrize(
    ("success", "reboot", "status", "tone", "subject"),
    [
        (True, False, "Update completed", "success", "Vault: 1 package updated"),
        (
            True,
            True,
            "Reboot needed",
            "warning",
            "Vault: reboot required to finish 1 package update",
        ),
        (False, True, "Update failed", "error", "Vault: package updates failed"),
    ],
)
def test_plugin_reports_apt_versions(
    monkeypatch: pytest.MonkeyPatch,
    result: send_email.PluginResult,
    success: bool,
    reboot: bool,
    status: str,
    tone: str,
    subject: str,
) -> None:
    apt_pkg.config.set(send_email.RECIPIENT_OPTION, "root")
    original_hook = sys.excepthook
    monkeypatch.setattr(sys, "excepthook", original_hook)
    monkeypatch.setattr(send_email, "installed_versions", lambda: {"curl:amd64": "1"})
    plugin = send_email.UnattendedUpgradesPluginSendEmail()
    monkeypatch.setattr(send_email, "installed_versions", lambda: {"curl:amd64": "2"})
    messages: list[EmailMessage] = []
    monkeypatch.setattr(send_email, "send_report", messages.append)
    result.success = success
    result.reboot_required = reboot
    plugin.postrun(result.model_dump())
    assert len(messages) == 1
    message = messages[0]
    assert message["Subject"] == subject
    report = payload(message)
    assert report.report.status == status
    assert report.report.tone == tone
    assert report.report.table.rows == [["curl:amd64", "1", "2"]]
    assert result.log_dpkg in base64.b64decode(report.attachments[0].data).decode()
    if reboot and success:
        assert report.report.action == "Reboot needed to complete updates"
        assert report.report.instruction == (
            "Schedule a reboot to complete the pending system changes."
        )
    if not success:
        assert report.report.diagnostic == result.result
        assert report.report.table.headers[-1] == "Current"


def test_success_without_changes_does_not_send(
    monkeypatch: pytest.MonkeyPatch, result: send_email.PluginResult
) -> None:
    monkeypatch.setattr(sys, "excepthook", sys.excepthook)
    monkeypatch.setattr(send_email, "installed_versions", lambda: {})
    sender = Mock()
    monkeypatch.setattr(send_email, "send_report", sender)
    plugin = send_email.UnattendedUpgradesPluginSendEmail()
    plugin.postrun(result.model_dump())
    sender.assert_not_called()


def test_uncaught_failure_sends_red_report_and_preserves_traceback(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    apt_pkg.config.set(send_email.RECIPIENT_OPTION, "root")
    original_hook = Mock()
    monkeypatch.setattr(sys, "excepthook", original_hook)
    monkeypatch.setattr(send_email, "installed_versions", lambda: {})
    messages: list[EmailMessage] = []
    monkeypatch.setattr(send_email, "send_report", messages.append)
    plugin = send_email.UnattendedUpgradesPluginSendEmail()
    error = RuntimeError("APT cache <error>")
    monkeypatch.setattr(send_email, "installed_versions", Mock(side_effect=error))
    plugin.report_exception(type(error), error, None)
    report = payload(messages[0])
    assert report.report.tone == "error"
    assert report.report.diagnostic == "APT cache <error>"
    assert "RuntimeError" in base64.b64decode(report.attachments[0].data).decode()
    original_hook.assert_called_once_with(type(error), error, None)


def test_missing_recipient_fails(result: send_email.PluginResult) -> None:
    apt_pkg.config.clear(send_email.RECIPIENT_OPTION)
    with pytest.raises(ValueError, match="Set Unattended-Upgrade::SendEmail::To"):
        send_email.build_report(result, [])


def test_dry_run_does_not_install_exception_hook(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr(send_email, "installed_versions", lambda: {})
    monkeypatch.setattr(sys, "argv", ["unattended-upgrade", "--dry-run"])
    original_hook = sys.excepthook
    send_email.UnattendedUpgradesPluginSendEmail()
    assert sys.excepthook is original_hook


def test_plugin_loads_without_module_registration() -> None:
    specification = importlib.util.spec_from_file_location(
        "unregistered_report_plugin", send_email.__file__
    )
    assert specification is not None
    assert specification.loader is not None
    module = importlib.util.module_from_spec(specification)
    specification.loader.exec_module(module)
    report = module.Report(
        status="Completed", tone="success", table={"headers": [], "rows": []}
    )
    assert report.model_dump(by_alias=True)["Status"] == "Completed"


def test_unchanged_held_packages_do_not_repeat_mail(
    monkeypatch: pytest.MonkeyPatch, result: send_email.PluginResult
) -> None:
    apt_pkg.config.set(send_email.RECIPIENT_OPTION, "root")
    monkeypatch.setattr(sys, "excepthook", sys.excepthook)
    monkeypatch.setattr(send_email, "installed_versions", lambda: {})
    messages: list[EmailMessage] = []
    monkeypatch.setattr(send_email, "send_report", messages.append)
    result.packages_kept_back = ["curl"]
    plugin = send_email.UnattendedUpgradesPluginSendEmail()
    plugin.postrun(result.model_dump())
    plugin.postrun(result.model_dump())
    assert len(messages) == 1
    assert "curl" in payload(messages[0]).report.summary
    result.packages_kept_back = []
    plugin.postrun(result.model_dump())
    result.packages_kept_back = ["curl"]
    plugin.postrun(result.model_dump())
    assert len(messages) == 2
