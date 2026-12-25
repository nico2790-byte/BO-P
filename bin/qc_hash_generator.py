"""
Nazi Zombies: Portable QuakeC CRC generator

Takes input .CSV files and outputs an FTEQCC-compilable
QuakeC struct with its contents, always assumes the first
entry should be IBM 3740 CRC16 hashed, adding its length
as an entry as well, for collision detection.
"""

import argparse
import csv
import os
import sys


def crc16_ibm3740(data):
    """Return the CRC-16/ARC (IBM 3740) checksum used by FTE QuakeC."""
    crc = 0
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ 0xA001 if crc & 1 else crc >> 1
    return crc & 0xffff


def qc_string(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'

def read_csv_data(input_file):
    with open(input_file, 'r', newline='', encoding='utf-8') as input_csv:
        reader = csv.reader(input_csv)
        try:
            columns = next(reader)
        except StopIteration:
            return [], []

        rows = []
        for row in reader:
            if not row:
                continue
            if len(row) != len(columns):
                raise ValueError(
                    f'Expected {len(columns)} columns, got {len(row)}: {row}'
                )
            rows.append(row)

    entries = []
    for row in rows:
        original = row[0]
        crc = crc16_ibm3740(original.encode('utf-8'))
        entries.append((crc, original, len(original), row))

    entries.sort(key=lambda entry: (entry[0], entry[1]))
    return columns, entries


def write_qc_file(output_file, struct_name, columns, entries):
    with open(output_file, 'w', encoding='utf-8', newline='\n') as output:
        output.write('var struct {\n')
        for index, column in enumerate(columns):
            output.write(
                f'float {column}_crc;\n'
                if index == 0
                else f'string {column};\n'
            )
        output.write('float crc_strlen;\n')
        output.write('}')
        output.write(f'{struct_name}[]=\n')
        output.write('{\n')

        for index, (crc, original, length, row) in enumerate(entries):
            output.write('{')
            output.write(str(crc))
            output.write(',')
            for value in row[1:]:
                output.write(qc_string(value))
                output.write(',')
            output.write(str(length))
            output.write('}')
            if index + 1 < len(entries):
                output.write(',')
            output.write(f' // {original}\n')

        output.write('};\n')

def fetch_cli_arguments():
    parser = argparse.ArgumentParser(description='IBM 3740 CRC16 hash generator in FTE QuakeC-readable data structure.')
    parser.add_argument('-i', '--input-file',
                        help='.CSV input file to parse.', required=True)
    parser.add_argument('-o', '--output-file',
                        help='File name for generated .QC file.', default='hashes.qc')
    parser.add_argument('-n', '--struct-name',
                        help='Name of the struct generated.', default='asset_conversion_table')
    return vars(parser.parse_args())

def main():
    args = fetch_cli_arguments()

    if not os.path.isfile(args['input_file']):
        print(f"Error: Input .CSV file does not exist: {args['input_file']}", file=sys.stderr)
        sys.exit(1)

    columns, entries = read_csv_data(args['input_file'])
    write_qc_file(
        args['output_file'],
        args['struct_name'],
        columns,
        entries,
    )

if __name__ == '__main__':
    main()
