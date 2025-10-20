#!/bin/bash

mash_exec=mash
# Directory with FASTA files
input_dir=$1
output_dir="output"
mkdir -p "$output_dir"

# Create MinHash sketches for all files
echo "Creating MinHash sketches..."
for file in "$input_dir"/*.fa; do
    base_name=$(basename "$file" .fa)
    $mash_exec sketch -k 21 -s 10000000 "$file" -o "$output_dir/$base_name.msh"
done

# Get a list of all sketches
sketches=("$output_dir"/*.msh)

# Create an empty matrix
matrix_file="pairwise_matrix.txt"
> "$matrix_file"  # Clear the file if it exists

# Write the matrix header (file names)
echo -n "sample" > "$matrix_file"
for sketch in "${sketches[@]}"; do
    base_name=$(basename "$sketch" .msh)
    echo -ne "\t$base_name" >> "$matrix_file"
done
echo >> "$matrix_file"

# Pairwise comparison of all files
echo "Calculating pairwise distances..."
for sketch1 in "${sketches[@]}"; do
    base_name1=$(basename "$sketch1" .msh)
    echo "$base_name1"
    # Write the current file name
    echo -n "$base_name1" >> "$matrix_file"

    for sketch2 in "${sketches[@]}"; do
        distance=$($mash_exec dist "$sketch1" "$sketch2" | awk '{print $3}')
        # Write the distance
        echo -ne "\t$distance" >> "$matrix_file"
    done
    # Move to a new line
    echo >> "$matrix_file"
done

echo "Pairwise comparison completed. Matrix saved to $matrix_file"
rm -r output
