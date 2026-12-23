#!/usr/bin/env bash
# This script checks production TiDB log checkpoints on SeaweedFS and emails operators when storage or reporting fails.
set -euo pipefail

readonly API=$1 RECIPIENT=$2
readonly FILER=http://localhost:8888/buckets/tack-backups
readonly MAX_AGE=900
readonly CURL=(curl -q --noproxy '*' --fail --silent --show-error --max-time 12)
readonly PREFIX_FILE="$STATE_DIRECTORY/prefix"
readonly NOW=$EPOCHSECONDS

# TiDB stores Unix milliseconds in the high bits of each timestamp.
check_timestamp() {
    local source=$1 timestamp=$2 age
    if [[ ! $timestamp =~ ^[1-9][0-9]{17}$ ]]; then
        echo "$source returned an invalid TiDB checkpoint."
        return 1
    fi
    age=$((NOW - (timestamp >> 18) / 1000))
    if ((age < -60 || age > MAX_AGE)); then
        echo "$source reports a checkpoint age of $age seconds. Check the backup task and clock."
        return 1
    fi
    echo "$source reports a checkpoint age of $age seconds."
}

check_operator() {
    local response="$RUNTIME_DIRECTORY/backup.json"
    local -a fields
    if ! "${CURL[@]}" --cacert ca.crt --header @authorization --output "$response" "$API"; then
        echo "Cannot read the TiDB Backup from Kubernetes. Check API access."
        return 1
    fi
    if ! jq -r -f backup.jq "$response" > "$RUNTIME_DIRECTORY/fields"; then
        echo "Check the production Backup location and metadata."
        return 1
    fi
    mapfile -t fields < "$RUNTIME_DIRECTORY/fields"
    if ((${#fields[@]} != 3)); then
        echo "Kubernetes returned incomplete metadata for the log backup."
        return 1
    fi
    if ! printf '%s\n' "${fields[0]}" > "$PREFIX_FILE"; then
        echo "Cannot save the log backup prefix on SeaweedFS."
        return 1
    fi
    if [[ ${fields[1]} != Running ]]; then
        echo "TiDB Operator reports ${fields[1]}. Compare the task and storage checkpoints before taking action."
        return 1
    fi
    check_timestamp "TiDB Operator" "${fields[2]}"
}

check_storage() {
    local prefix directory file timestamp size
    local listing="$RUNTIME_DIRECTORY/listing.json" checkpoint="$RUNTIME_DIRECTORY/checkpoint"
    # Keep checking storage during Kubernetes outages using the last confirmed prefix.
    if ! read -r prefix < "$PREFIX_FILE" || [[ ! $prefix =~ ^tack-prod/tidb/logs/log-[0-9t-]+$ ]]; then
        echo "SeaweedFS needs a valid log backup prefix from Kubernetes."
        return 1
    fi
    directory="$FILER/$prefix/v1/global_checkpoint"
    if ! "${CURL[@]}" --header 'Accept: application/json' --output "$listing" "$directory/"; then
        echo "Cannot list $directory/. Check the SeaweedFS Filer."
        return 1
    fi
    if ! jq -er -f stores.jq "$listing" > "$RUNTIME_DIRECTORY/stores"; then
        echo "Check $directory/ for missing or extra TiKV checkpoints."
        return 1
    fi
    while read -r file; do
        if ! "${CURL[@]}" --max-filesize 8 --output "$checkpoint" "$directory/$file"; then
            echo "Cannot read $file in $directory/."
            return 1
        fi
        if ! stat --format=%s "$checkpoint" > "$RUNTIME_DIRECTORY/size" ||
            ! read -r size < "$RUNTIME_DIRECTORY/size" || [[ $size != 8 ]]; then
            echo "Expected eight bytes in $file in $directory/."
            return 1
        fi
        if ! od --endian=little --address-radix=n --format=u8 "$checkpoint" > "$RUNTIME_DIRECTORY/timestamp" ||
            ! read -r timestamp < "$RUNTIME_DIRECTORY/timestamp"; then
            echo "Cannot decode $file in $directory/."
            return 1
        fi
        if ! check_timestamp "SeaweedFS $file" "$timestamp"; then
            return 1
        fi
    done < "$RUNTIME_DIRECTORY/stores"
}

report() {
    local source=$1 status=$2
    local alarm="$STATE_DIRECTORY/$source"
    local message="$RUNTIME_DIRECTORY/$source"
    echo "Production TiDB log backup check $status ($source)."
    cat "$message"
    if [[ $status == healthy && ! -e $alarm ]]; then
        return
    fi
    if [[ $status == failed && -e $alarm ]]; then
        return
    fi
    if ! printf 'To: %s\nSubject: Production TiDB log backup check %s (%s)\n\n' \
        "$RECIPIENT" "$status" "$source" > "$RUNTIME_DIRECTORY/mail" ||
        ! cat "$message" >> "$RUNTIME_DIRECTORY/mail" ||
        ! sendmail -t < "$RUNTIME_DIRECTORY/mail"; then
        echo "Cannot send the $source notification. Check the mail relay." >&2
        return 1
    fi
    if [[ $status == failed ]]; then
        touch "$alarm"
    else
        rm -- "$alarm"
    fi
}

result=0
operator=healthy
storage=healthy
if ! check_operator > "$RUNTIME_DIRECTORY/operator" 2>&1; then
    operator=failed
    result=1
fi
if ! check_storage > "$RUNTIME_DIRECTORY/storage" 2>&1; then
    storage=failed
    result=1
fi
if ! report operator "$operator"; then
    result=1
fi
if ! report storage "$storage"; then
    result=1
fi
exit "$result"
