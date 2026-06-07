# cfstats Parser

A lightweight Bash script to parse Apache Cassandra `cfstats` output and extract key storage metrics per keyspace and table.

## Overview

This tool parses the output of Cassandra's `nodetool cfstats` command to extract and format storage statistics in a tab-delimited format, making it easy to analyze disk usage across nodes and datacenters.

## Features

- Extracts keyspace and table names
- Parses live and total space usage metrics
- Tab-delimited output for easy piping and filtering
- Handles multiple tables and keyspaces in a single file

## Requirements

- Bash 4.0+
- Standard Unix utilities (`grep`, `find`)

## Installation

```bash
git clone <repository-url>
cd cfstats_parser
chmod +x parse_cfstat.sh
```

## Usage

### Basic Usage

```bash
./parse_cfstat.sh <cfstats_file>
```

**Example:**
```bash
./parse_cfstat.sh /path/to/cfstats
```

**Output format:**
```
keyspace: mykeyspace    table: my_table    live: 2768120345    total: 2768120345
```

### Advanced Usage

**Analyze multiple nodes across datacenters:**

```bash
# DC1 analysis
echo "+++++ DC1 +++++"
find . -name cfstats | grep -E 'dc1_ip1|dc1_ip2' | while read f; do
    echo "+++ $f +++"
    ./parse_cfstat.sh $f | grep -E 'mykeyspace' | grep -E 'my_table|my_table_2'
done
```

**Filter specific keyspaces:**

```bash
./parse_cfstat.sh cfstats | grep -E 'OpsCenter'
```

**Compare storage across nodes:**

```bash
find . -name cfstats | while read f; do
    echo "+++ $f +++"
    ./parse_cfstat.sh $f | grep 'my_keyspace'
done
```

## Output Format

The script outputs tab-delimited data with the following fields:

| Field | Description |
|-------|-------------|
| `keyspace` | Cassandra keyspace name |
| `table` | Table name within the keyspace |
| `live` | Space used (live) in bytes |
| `total` | Space used (total) in bytes |

## Use Cases

- **Capacity Planning**: Identify tables consuming the most disk space
- **Data Distribution Analysis**: Compare storage across nodes to detect imbalances
- **Troubleshooting**: Detect anomalies like doubled data from failed rebuilds
- **Monitoring**: Track storage growth over time

## Example Output

See [`output_sample.txt`](output_sample.txt) for real-world usage examples showing:
- Multi-datacenter analysis
- Storage comparison across nodes
- Detection of data distribution anomalies

## Error Handling

The script validates input and provides clear error messages:

```bash
# Missing file argument
$ ./parse_cfstat.sh
Usage: ./parse_cfstat.sh <cfstat_file>

# File not found
$ ./parse_cfstat.sh nonexistent
Error: File 'nonexistent' not found
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

[Add your license here]

## Author

Made with Bob