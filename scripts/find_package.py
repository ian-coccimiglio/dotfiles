#!/usr/bin/env python3
"""
Environment Package Scanner
Scans all conda environments for specific packages
"""

import subprocess
import sys
import json
import argparse
from pathlib import Path

def get_conda_envs():
    """Get list of all conda environments"""
    try:
        result = subprocess.run(['conda', 'env', 'list', '--json'], 
                              capture_output=True, text=True, check=True)
        data = json.loads(result.stdout)
        return data['envs']
    except Exception as e:
        print(f"Error getting environments: {e}")
        return []

def scan_env_for_package(env_path, package_name):
    """Check if package is installed in specific environment"""
    env_name = Path(env_path).name
    
    try:
        # Try conda list first
        result = subprocess.run(['conda', 'list', '-p', env_path, package_name], 
                              capture_output=True, text=True, check=True)
        
        lines = [line for line in result.stdout.split('\n') 
                if line and not line.startswith('#')]
        
        if lines:
            return {'found': True, 'method': 'conda', 'info': lines}
            
        # Also try pip list as fallback
        pip_path = Path(env_path) / 'bin' / 'pip'
        if not pip_path.exists():
            pip_path = Path(env_path) / 'Scripts' / 'pip.exe'  # Windows
            
        if pip_path.exists():
            result = subprocess.run([str(pip_path), 'list', '--format=freeze'], 
                                  capture_output=True, text=True)
            
            pip_packages = [line for line in result.stdout.split('\n') 
                           if package_name.lower() in line.lower()]
            
            if pip_packages:
                return {'found': True, 'method': 'pip', 'info': pip_packages}
                
    except subprocess.CalledProcessError:
        pass
    
    return {'found': False}

def main():
    parser = argparse.ArgumentParser(description='Scan conda environments for packages')
    parser.add_argument('package', help='Package name to search for')
    parser.add_argument('--json', action='store_true', help='Output as JSON')
    parser.add_argument('--verbose', '-v', action='store_true', help='Verbose output')
    
    args = parser.parse_args()
    
    envs = get_conda_envs()
    if not envs:
        print("No conda environments found!")
        return
    
    results = {}
    found_count = 0
    
    print(f"Scanning {len(envs)} environments for '{args.package}'...")
    if args.verbose:
        print("-" * 50)
    
    for env_path in envs:
        env_name = Path(env_path).name if Path(env_path).name != 'envs' else 'base'
        
        if args.verbose:
            print(f"Checking {env_name}...", end=' ')
        
        result = scan_env_for_package(env_path, args.package)
        
        if result['found']:
            found_count += 1
            results[env_name] = result
            
            if args.verbose:
                print(f"✓ FOUND ({result['method']})")
                for info in result['info']:
                    print(f"  {info}")
            else:
                print(f"✓ Found in: {env_name}")
        elif args.verbose:
            print("✗")
    
    if args.json:
        print(json.dumps(results, indent=2))
    elif not found_count:
        print(f"\n'{args.package}' not found in any environment")
    else:
        print(f"\nFound '{args.package}' in {found_count} environment(s)")

if __name__ == "__main__":
    main()
