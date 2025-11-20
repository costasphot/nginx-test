# plot_results.py

from __future__ import annotations
from typing import Final

import matplotlib
matplotlib.use("Agg")  # Disables Tkinter backend
import matplotlib.pyplot as plt
import pandas as pd
import os
import sys

# Constants

OUTPUT_P95_PNG:  Final[str] = "p95_vs_replicas.png"
OUTPUT_MEAN_PNG: Final[str] = "mean_vs_replicas.png"


# ------------------------------------------------------------

# Helper functions

def GetCsvArgument() -> str:
  """Return the CSV file path passed by the user."""
  if len(sys.argv) != 2:
    print("Usage: python plot_results.py <path/to/results_summary.csv>")
    sys.exit(1)
  
  csv_path = sys.argv[1]

  if not csv_path.lower().endswith("results_summary.csv"):
    print("[Error] The provided file must be named 'results_summary.csv'.")
    sys.exit(1)
  
  return csv_path


def ValidateCsv(path: str) -> None:
  """Ensure the CSV file exists and is readable."""

  csv_exists: bool = os.path.isfile(path)
  if not csv_exists:
    print(f"[Error] The CSV file not found: {path}")
    sys.exit(1)
  
  csv_readable: bool = os.path.getsize(path) != 0
  if not csv_readable:
    print(f"[Error] The CSV file is empty: {path}")
    sys.exit(1)


def ValidateDataframeColumns(table: pd.DataFrame) -> None:
  """Ensure the CSV contains the required columns."""

  required_columns: set[str]        = { "replicas", "mean_ms", "p95_ms" }
  missing_columns:  Final[set[str]] = required_columns - set(table.columns)

  if missing_columns:
    print(f"[Error] The CSV is missing required columns: {missing_columns}")
    print(f"- The expected columns are: replicas, mean_ms, p95_ms")
    sys.exit(1)


def ValidateDataRanges(table: pd.DataFrame) -> None:
  """Ensures the numeric values are valid and non-negative."""
  
  if (table < 0).any().any():
    print("[Error] The CSV contains negative values, which are invalid for timing data.")
    sys.exit(1)
  
  if table["replicas"].duplicated().any():
    print("[Error] The CSV contains duplicate replica numbers.")
    sys.exit(1)


# ------------------------------------------------------------

# Plotting Helpers

def PlotLine(
    x_data: pd.Series,
    y_data: pd.Series,
    title: str,
    x_label: str,
    y_label: str,
    output_file: str,
    color: str = "blue"
) -> None:
  """Create and save a simple line plot."""

  plt.figure(figsize=(8, 5))  # type: ignore
  plt.plot(x_data, y_data, marker="o", color=color)  # type: ignore
  plt.title(title)  # type: ignore
  plt.xlabel(x_label)  # type: ignore
  plt.ylabel(y_label)  # type: ignore
  plt.grid(True)  # type: ignore
  plt.tight_layout()
  plt.savefig(output_file, dpi=150)  # type: ignore
  plt.close()

  print(f"[Info] Successfully saved plot: {output_file}")


# ------------------------------------------------------------

def main() -> None:
  CSV_FILE = GetCsvArgument()

  # Validate the CSV
  ValidateCsv(CSV_FILE)

  # Load the CSV
  try:
    results_table: pd.DataFrame = pd.read_csv(CSV_FILE)  # type: ignore

  except Exception as exception:
    print("[Error] Failed to parse the CSV:")
    print(exception)
    sys.exit(1)
  
  # Convert the columns to numeric types
  numeric_columns = [ "replicas", "mean_ms", "p95_ms" ]
  for column in numeric_columns:
    results_table[column] = pd.to_numeric(results_table[column], errors="coerce")  # type: ignore
  
  # Check for any conversion failures
  if results_table[numeric_columns].isna().any().any():
    print("[Error] One or more numeric fields couldn't be converted.")
    print(results_table[numeric_columns])
    sys.exit(1)
  
  # Validate the data's structure and values
  ValidateDataframeColumns(results_table)
  ValidateDataRanges(results_table)

  # Extract the data (table -> )
  replicas   = results_table["replicas"]
  mean_times = results_table["mean_ms"]
  p95_times  = results_table["p95_ms"]

  # Make sure we're dealing with numbers
  if not pd.api.types.is_numeric_dtype(replicas):
    print("[Error] The column 'replicas' must be numeric.")
    sys.exit(1)

  if not pd.api.types.is_numeric_dtype(mean_times):
    print("[Error] The column 'mean_ms' must be numeric.")
    sys.exit(1)

  if not pd.api.types.is_numeric_dtype(p95_times):
    print("[Error] The column 'p95_ms' must be numeric.")
    sys.exit(1)

  # Generate the graphs
  PlotLine(
      replicas,
      p95_times,
      "95th Percentile Response Time vs NGINX Replicas",
      "Number of Replicas",
      "95th Percentile (ms)",
      OUTPUT_P95_PNG,
      color="green"
  )

  PlotLine(
      replicas,
      mean_times,
      "Mean Response Time vs NGINX Replicas",
      "Number of Replicas",
      "Mean Time (ms)",
      OUTPUT_MEAN_PNG,
      color="orange"
  )

  print("[Info] All graphs were successfully generated.\n")


if __name__ == "__main__":
  main()
