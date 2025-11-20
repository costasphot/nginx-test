#!/bin/bash

# Usage: ./parse_results.sh <directory_containing_nginx_X.txt>

INPUT_DIR="$1"

if [ -z "$INPUT_DIR" ]; then
  echo "Usage: ./parse_results.sh <directory>"
  exit 1
fi

CSV_OUTPUT_FILE="${INPUT_DIR}/results_summary.csv"

echo "replicas,mean_ms,p95_ms" > "${CSV_OUTPUT_FILE}"

for file in "${INPUT_DIR}"/nginx_*.txt; do
  # Extract the replica number
  replicas=$(basename "${file}" | sed 's/nginx_//; s/.txt//')

  # Extract the mean time per request (in milliseconds)
  mean_ms=$(grep "Time per request:" "${file}" | head -n 1 | awk '{print $4}')
  
  # Extract the 95th percentile (in milliseconds)
  p95_ms=$(grep "95%" "${file}" | awk '{print $2}')

  # Validate the extraction before returning
  if [[ -z "${mean_ms}" || -z "${p95_ms}" ]]; then
    echo "[Warning] Couldn't parse ${file}; skipping."
    continue
  fi

  echo "${replicas},${mean_ms},${p95_ms}" >> "${CSV_OUTPUT_FILE}"
done

# Sort the CSV by replica count ascending (so graphs are clean)
sort -n -t, -k1,1 "${CSV_OUTPUT_FILE}" -o "${CSV_OUTPUT_FILE}"

echo "The CSV was saved to: ${CSV_OUTPUT_FILE}"
