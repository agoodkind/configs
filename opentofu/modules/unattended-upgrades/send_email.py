#!/usr/bin/env python3
# This plugin collects APT version changes and submits structured upgrade reports to send-email for unattended-upgrades.
from __future__ import annotations

import base64
import socket
import subprocess
import sys
import traceback
from email.message import EmailMessage
from pathlib import Path
from types import TracebackType
from typing import Literal

import apt
import apt_pkg
from pydantic import BaseModel, ConfigDict, Field, JsonValue
from pydantic.alias_generators import to_pascal

RECIPIENT_OPTION = "Unattended-Upgrade::SendEmail::To"
SENDMAIL = "/usr/sbin/sendmail"
SEND_TIMEOUT = 30
REBOOT_REQUIRED = Path("/var/run/reboot-required")
REPORT_STATE = Path("/var/lib/unattended-upgrades/send-email.json")
NOT_INSTALLED = "Not installed"
REPORT_MEDIA_TYPE = "vnd.send-email+json"


class PluginResult(BaseModel):
    plugin_api: Literal["1.0"]
    hostname: str
    success: bool
    result: str
    packages_upgraded: list[str]
    packages_kept_back: list[str]
    packages_removed: list[str]
    packages_kept_installed: list[str]
    reboot_required: bool
    log_dpkg: str
    log_unattended_upgrades: str | None = None


class ReportState(BaseModel):
    kept_back: list[str] = Field(default_factory=list)


class MailFields(BaseModel):
    model_config = ConfigDict(alias_generator=to_pascal, populate_by_name=True)


class ReportTable(MailFields):
    headers: list[str]
    rows: list[list[str]]


class Report(MailFields):
    category: str = "System updates"
    status: str
    tone: Literal["success", "warning", "error"]
    summary: str = ""
    action: str = ""
    instruction: str = ""
    diagnostic: str = ""
    table: ReportTable


class Attachment(MailFields):
    filename: str = "update-log.txt"
    mime_type: str = Field(default="text/plain", alias="MIMEType")
    data: str
    description: str = "The attachment contains the complete update log."


class ReportMessage(MailFields):
    caller: str = "unattended-upgrade"
    report: Report
    attachments: list[Attachment]


# Native plugin loader does not register modules in sys.modules.
# Resolve postponed annotations against this plugin namespace.
for model in (PluginResult, ReportState, ReportTable, Report, Attachment, ReportMessage):
    model.model_rebuild(_types_namespace=globals())


def installed_versions() -> dict[str, str]:
    versions: dict[str, str] = {}
    with apt.Cache() as cache:
        for package in cache:
            if package.installed is not None:
                versions[package.fullname] = package.installed.version
    return versions


def changed_versions(
    previous: dict[str, str], current: dict[str, str]
) -> list[list[str]]:
    rows: list[list[str]] = []
    for name in sorted(previous.keys() | current.keys()):
        before = previous.get(name, NOT_INSTALLED)
        after = current.get(name, NOT_INSTALLED)
        if before != after:
            rows.append([name, before, after])
    return rows


def build_report(
    result: PluginResult,
    rows: list[list[str]],
    log_description: str = "The attachment contains the complete update log.",
) -> EmailMessage:
    report = Report(
        status="Update completed",
        tone="success",
        table=ReportTable(headers=["Package", "Previous", "Installed"], rows=rows),
    )
    count = len(rows)
    if count == 1:
        subject = f"{result.hostname}: 1 package updated"
    else:
        subject = f"{result.hostname}: {count} packages updated"
    if not rows:
        subject = f"{result.hostname}: update run completed"
    if result.reboot_required:
        report.status = "Reboot needed"
        report.tone = "warning"
        report.action = "Reboot needed to complete updates"
        report.instruction = "Schedule a reboot to complete the pending system changes."
        if count == 1:
            subject = f"{result.hostname}: reboot required to finish 1 package update"
        elif count:
            subject = (
                f"{result.hostname}: reboot required to finish {count} package updates"
            )
        else:
            subject = f"{result.hostname}: reboot required to complete updates"
    if not result.success:
        subject = f"{result.hostname}: package updates failed"
        report.status = "Update failed"
        report.tone = "error"
        report.action = "Resolve the package update error"
        report.instruction = (
            "Review the attached update log and correct the reported error "
            "before retrying."
        )
        report.diagnostic = result.result
        report.table.headers = ["Package", "Previous", "Current"]

    notes: list[str] = []
    for label, packages in (
        ("Packages kept back", result.packages_kept_back),
        ("Packages removed", result.packages_removed),
        ("Packages kept from automatic removal", result.packages_kept_installed),
    ):
        if packages:
            notes.append(f"{label}: {', '.join(packages)}")
    report.summary = "\n".join(notes)
    log = "\n\n".join(
        [result.result, result.log_dpkg, result.log_unattended_upgrades or ""]
    )
    payload = ReportMessage(
        report=report,
        attachments=[
            Attachment(
                data=base64.b64encode(log.encode()).decode("ascii"),
                description=log_description,
            )
        ],
    )
    recipient = apt_pkg.config.find(RECIPIENT_OPTION)
    if not recipient:
        raise ValueError(f"Set {RECIPIENT_OPTION} to the report recipient")
    message = EmailMessage()
    message["To"] = recipient
    message["Subject"] = subject
    message.set_content(
        payload.model_dump_json(by_alias=True).encode(),
        maintype="application",
        subtype=REPORT_MEDIA_TYPE,
        cte="base64",
    )
    return message


def send_report(message: EmailMessage) -> None:
    subprocess.run(
        [SENDMAIL, "-oi", "-t"],
        input=message.as_bytes(),
        check=True,
        timeout=SEND_TIMEOUT,
    )


class UnattendedUpgradesPluginSendEmail:
    def __init__(self) -> None:
        # Snapshot installed versions before unattended-upgrades changes cache state.
        self.previous = installed_versions()
        self.original_exception_hook = sys.excepthook
        if "--dry-run" not in sys.argv:
            sys.excepthook = self.report_exception

    def postrun(self, result: dict[str, JsonValue]) -> None:
        summary = PluginResult.model_validate(result)
        rows = changed_versions(self.previous, installed_versions())
        if REPORT_STATE.exists():
            previous_report = ReportState.model_validate_json(REPORT_STATE.read_bytes())
        else:
            previous_report = ReportState()
        state = ReportState(kept_back=sorted(summary.packages_kept_back))
        new_holds = bool(state.kept_back) and state != previous_report
        if not summary.success or rows or new_holds:
            send_report(build_report(summary, rows))
        if state != previous_report:
            temporary = REPORT_STATE.with_suffix(".new")
            temporary.write_text(state.model_dump_json())
            temporary.replace(REPORT_STATE)

    def report_exception(
        self,
        exception_type: type[BaseException],
        exception: BaseException,
        trace: TracebackType | None,
    ) -> None:
        # unattended-upgrades calls postrun for results but skips it for uncaught errors.
        diagnostic = "".join(traceback.format_exception(exception_type, exception, trace))
        summary = PluginResult(
            plugin_api="1.0",
            hostname=socket.getfqdn(),
            success=False,
            result=str(exception),
            packages_upgraded=[],
            packages_kept_back=[],
            packages_removed=[],
            packages_kept_installed=[],
            reboot_required=REBOOT_REQUIRED.exists(),
            log_dpkg="",
            log_unattended_upgrades=diagnostic,
        )
        try:
            # An APT cache failure must not require another cache read to report it.
            send_report(
                build_report(
                    summary, [], "The attachment contains the complete error traceback."
                )
            )
        finally:
            self.original_exception_hook(exception_type, exception, trace)
