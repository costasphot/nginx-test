# NGINX Load Tester with Apache Benchmark

## Initial Configuration

### Setup the Docker containers

First of all, build my NGINX image from the Dockerfile:

```bash
docker build -t nginx-test:latest .
```

Then, build all the images with Docker Compose:

```bash
docker compose build
```

And finally run the containers:

```bash
docker compose up -d
```

Note: If needed, to stop the containers from running, run:

```bash
docker compose down
```

or simply go to Docker Desktop and stop them from there.

### Running the bash scripts

To execute the bash scripts, a Linux terminal is needed; or Git Bash on Windows,
which is included when downloading [Git](https://git-scm.com/install/).

### Create the virtual environment

There are some libraries required to run the python script, in order to plot the result graphs.
First, we need to open a Linux/MacOS terminal (or Git Bash if on Windows), and run:

```bash
python3 -m venv venv
```

### Add the dependencies inside the virtual environment

If on Windows, run:

```bash
source venv/scripts/activate
```

or if on Linux/MacOS, run:

```bash
source venv/bin/activate
```

## How to run it (from start to finish - simple steps)

1. Configure the three (3) test parameters found in `run_tests.sh`.
2. Go to the root directory (of course exit the ).

To run the tests for the NGINX pool of 1 up to 10 NGINX containers, run:

```bash
./run_tests.sh
```

Then, we'll need to convert the results into a CSV file:

```bash
./parse_results.sh ./results/<test_output_dir>/
```

And finally, enter the virtual environment scope, and run the python script
to extract the data from the CSV file and plot the graphs:

On Windows:

```bash
source venv/scripts/activate
python plot_results.py ./results/<test_output_dir>/results_summary.csv
```

or on Linux:

```bash
source venv/bin/activate
python plot_results.py ./results/<test_output_dir>/results_summary.csv
```

3. The graphs were generated, and can be found in the root directory as `p95_vs_replicas.png` and `mean_vs_replicas.png` respectively.
