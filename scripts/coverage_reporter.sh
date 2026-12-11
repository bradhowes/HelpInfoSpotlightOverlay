#!/bin/bash

# set -x

# The default code coverage output from `xcodebuild test -enableCodeCoverage YES` is misleading since it contains stats
# for the test files themselves. This script goes through the xcov archive and extracts those paths that have
# '/Features/Sources/' in them. It then generates a new report using just those files. Major PITA.

# There must be an an archive file to use
# shellcheck disable=SC2086
platform="${1}"
if [[ -z "${platform}" ]]; then
  echo "*** missing platform tag (iOS or macOS)"
  exit 1
fi

set -- ${PWD}/.DerivedData-${platform}/Logs/Test/*.xcresult
archive="${1}"
if [[ ! -d "${archive}" ]]; then
  echo "*** no archive found for platform '${platform}'"
  exit 1
fi

files="${PWD}/coverage/iOS/files.txt"
stats="${PWD}/coverage/iOS/stats.txt"

# Generate the list of source files to process. We only want non-test files.
pat="/Sources/HelpInfoSpotlightOverlay/"
if [[ ! -f "${files}" ]]; then
  echo "-- creating '${files}' file"
  rm -f "${stats}"
  xcrun xccov view --archive --file-list "${archive}" | grep "${pat}" >"${files}"
else
  echo "-- using existing '${files}' file"
fi

# For each source file, get its coverage stats as a JSON object
if [[ ! -f "${stats}" ]]; then
  echo "-- creating '${stats}' file"
  while read -r line; do
    xcrun xccov view --report --functions-for-file "${line}" --json "${archive}" >>"${stats}"
  done <"${files}"
else
  echo "-- using existing '${stats}' file"
fi

# The `$stats` file now has an entry for each file. Use `-s` to treat as one array instead of N arrays, then:
# - take first (only) element and get its `functions` attribute
# - for each function object, get the sum of the `coveredLines` and `executableLines` attributes as an array of two values
# - get sums of all of the file coverage sums as an array of two values
# - calculate the coverage percentage by operating on the two values
#
pct=$(jq -s 'map(first|.functions|[map(.coveredLines),map(.executableLines)|add])|[map(.[0]),map(.[1])|add]|.[0]/.[1]*100.0' <"${stats}")
printf "%.1f%%\n" "${pct}"
