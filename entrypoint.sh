#!/usr/bin/env bash

# duck's exit code must survive `log=$(duck ... | tee ...)`. Without pipefail,
# PIPESTATUS reflects the pipeline *inside* the command substitution subshell,
# which the outer shell never sees — the assignment itself always "succeeds",
# so $exitcode below is silently 0 even when duck failed.
set -o pipefail

# Collect arguments in an array to pass values containing whitespace or glob
# characters, such as passwords, to duck unchanged.
OPERATION=()

# INPUT_PATH and INPUT_ARGS are deliberately left unquoted to allow for glob
# patterns and multiple arguments.
case "$INPUT_MODE" in
	raw) ;;
	list) OPERATION+=(--list "$INPUT_URL");;
	longlist) OPERATION+=(--longlist "$INPUT_URL");;
	upload) OPERATION+=(--upload "$INPUT_URL" $INPUT_PATH);;
	download) OPERATION+=(--download "$INPUT_URL" $INPUT_PATH);;
	delete) OPERATION+=(--delete "$INPUT_URL");;
	purge) OPERATION+=(--purge "$INPUT_URL");;
	*) exit 1;;
esac

if [[ -n "$USERNAME" ]]; then
	OPERATION+=(--username "$USERNAME")
fi
if [[ -n "$PASSWORD" ]]; then
	OPERATION+=(--password "$PASSWORD")
fi
if [[ -n "$IDENTITY" ]]; then
	OPERATION+=(--identity "$IDENTITY")
fi

# Run duck, streaming combined stdout/stderr to the console while capturing it
# for the `log` output. Without the tee the output is swallowed into the step
# output and a failure shows up with an empty log.
 if [[ -n "${USERNAME:-}" ]]; then
   echo "::add-mask::$USERNAME"
 fi
 if [[ -n "${PASSWORD:-}" ]]; then
   echo "::add-mask::$PASSWORD"
 fi
log=$(duck -q -y "${OPERATION[@]}" $INPUT_ARGS 2>&1 | tee /dev/stderr)
exitcode=${PIPESTATUS[0]}

echo 'log<<EOF' >> $GITHUB_OUTPUT
echo "$log" >> $GITHUB_OUTPUT
echo 'EOF' >> $GITHUB_OUTPUT

exit $exitcode;
