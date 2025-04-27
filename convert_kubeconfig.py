#!/usr/bin/env python3
import json
import yaml
import sys
import os
import argparse

def convert_kubeconfig(input_file, output_file):
    with open(input_file, 'r') as json_file:
        kubeconfig = json.load(json_file)
    
    with open(output_file, 'w') as yaml_file:
        yaml.dump(kubeconfig, yaml_file, default_flow_style=False)
    
    print(f"Converted {input_file} to {output_file}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Convert kubeconfig from JSON to YAML')
    parser.add_argument('--input', default='kubeconfig.json', help='Input JSON file')
    parser.add_argument('--output', default='kubeconfig.yaml', help='Output YAML file')
    args = parser.parse_args()
    
    convert_kubeconfig(args.input, args.output)
