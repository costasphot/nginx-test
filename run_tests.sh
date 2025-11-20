#!/bin/bash

# To execute it, right-click and click 'Run in Git Bash'

# Turn off history expansion ONLY inside this script, so that my <!> echo can work
set +o histexpand

echo -ne "\033]0;NGINX Scaling Test using AB (replicas: 1-10)\007"
clear

# Create the 'results' directory if it doesn't exist
mkdir -p "./results/"

# Detect the starting replica count
ORIGINAL_REPLICA_COUNT=$(docker compose ps nginx | grep -v "^NAME" | wc -l)
echo "The original replica count was ${ORIGINAL_REPLICA_COUNT} (temporarily saved)."
echo

# Define the test parameters
REQUEST_COUNT=2000
CONCURRENCY_LEVEL=100
MAX_REPLICA_COUNT=10

# Validate the test parameters
if (( REQUEST_COUNT < 1 )); then
  echo "[Error] 'REQUEST_COUNT' must be positive (> 0)."
  exit 1
fi

if (( CONCURRENCY_LEVEL < 1 )); then
  echo "[Error] 'CONCURRENCY_LEVEL' must be positive (> 0)."
  exit 1
fi

if (( MAX_REPLICA_COUNT < 1 || MAX_REPLICA_COUNT > 20 )); then
  echo "[Error] 'MAX_REPLICA_COUNT' must be positive (> 0)."
  exit 1
fi

# Sort the tests properly in a test-specific directory
OUTPUT_DIR="results/reqc${REQUEST_COUNT}-conc${CONCURRENCY_LEVEL}-rplc${MAX_REPLICA_COUNT}/"  # Example: results/req1000-cc50/

if [ -d "${OUTPUT_DIR}" ] && [ "$(ls -a ${OUTPUT_DIR})" ]; then
  echo "<!> This test already exists! <!>"
  echo "You can see the results in: ${OUTPUT_DIR}"
  echo "Skipping test execution."
  echo
  read -rp "Press ENTER to exit..."
  exit 0
fi

mkdir -p "./${OUTPUT_DIR}"

echo "Starting NGINX scaling test..."
echo "Request count: ${REQUEST_COUNT}"
echo "Concurrency level: ${CONCURRENCY_LEVEL}"
echo "Max replica count: ${MAX_REPLICA_COUNT}"
echo

for i in $(seq 1 ${MAX_REPLICA_COUNT}); do
  echo "._.-._.-._.-._.-._.-._.-._.-._.-._."
  echo "   Scaling NGINX replicas to ${i}"
  echo ".-._.-._.-._.-._.-._.-._.-._.-._.-."

  # Scale the NGINX pool
  docker compose up -d --scale nginx=${i}

  # Give some time to the containers to stabilize
  sleep 3

  # Define the output filename
  OUTPUT_FILE="${OUTPUT_DIR}nginx_${i}.txt"  # Example: results/req1000-cc50/nginx_1.txt

  # Stress the NGINX pool
  echo "Running ApacheBenchmark..."
  docker compose run --rm apachebench \
      "ab -n ${REQUEST_COUNT} -c ${CONCURRENCY_LEVEL} http://haproxy:80/" \
      > "${OUTPUT_FILE}" 2>&1

  echo "Saved results to: ${OUTPUT_FILE}"
  echo
done

echo "._.-._.-._.-._.-._.-._.-._.-._.-._.-._.-._."
echo "           All tests completed."
echo " Results stored in ${OUTPUT_DIR}"
echo ".-._.-._.-._.-._.-._.-._.-._.-._.-._.-._.-."
echo

# Restore the original replica count
if [ "$ORIGINAL_REPLICA_COUNT" -ne "$MAX_REPLICA_COUNT" ]; then
  echo "Restoring NGINX pool to ${ORIGINAL_REPLICA_COUNT} replicas..."
  docker compose up -d --scale nginx=${ORIGINAL_REPLICA_COUNT}
else
  echo "NGINX replicas already at ${MAX_REPLICA_COUNT} - no restore needed."
fi

echo
read -rp "Press ENTER to exit the terminal..."
