#!/bin/bash

# Script to parse cfstat output and extract key metrics
# Usage: ./parse_cfstat.sh <cfstat_file>

if [ $# -eq 0 ]; then
    echo "Usage: $0 <cfstat_file>"
    exit 1
fi

input_file="$1"

if [ ! -f "$input_file" ]; then
    echo "Error: File '$input_file' not found"
    exit 1
fi

# Initialize variables
keyspace=""
table=""
space_live=""
space_total=""

# Read the file line by line
while IFS= read -r line; do
    # # Extract IP address from +++ line
    # if [[ "$line" =~ ^\+\+\+.*nodes/([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)/ ]]; then
    #     ip="${BASH_REMATCH[1]}"
    # fi
    
    # Extract Keyspace name (after "Keyspace : ")
    if [[ "$line" =~ ^Keyspace\ :\ (.+)$ ]]; then
        keyspace=$(echo "${BASH_REMATCH[1]}" | xargs)  # xargs trims whitespace
    fi
    
    # Extract Table name (after "Table: ")
    if [[ "$line" =~ ^[[:space:]]+Table:\ (.+)$ ]]; then
        table=$(echo "${BASH_REMATCH[1]}" | xargs)
    fi
    
    # Extract Space used (live)
    if [[ "$line" =~ ^[[:space:]]+Space\ used\ \(live\):\ ([0-9]+)$ ]]; then
        space_live="${BASH_REMATCH[1]}"
    fi
    
    # Extract Space used (total)
    if [[ "$line" =~ ^[[:space:]]+Space\ used\ \(total\):\ ([0-9]+)$ ]]; then
        space_total="${BASH_REMATCH[1]}"
        
        # Print the collected data when we have all values
        if [ -n "$keyspace" ] && [ -n "$table" ] && [ -n "$space_live" ] && [ -n "$space_total" ]; then
            printf "keyspace: %s\ttable: %s\tlive: %s\ttotal: %s\n" "$keyspace" "$table" "$space_live" "$space_total"
        fi
        
        # Reset table-specific variables for next iteration
        table=""
        space_live=""
        space_total=""
    fi
done < "$input_file"

# Made with Bob
