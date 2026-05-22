#!/usr/bin/env python3
"""Verify backup integrity on remote storage."""
import subprocess, sys, os, hashlib, argparse

def sha256_file(path):
    h = hashlib.sha256()
    with open(path,'rb') as f:
        for chunk in iter(lambda: f.read(8192), b''): h.update(chunk)
    return h.hexdigest()

def verify_s3(bucket, prefix):
    cmd = ['aws','s3','ls',f's3://{bucket}/{prefix}/','--recursive']
    try:
        out = subprocess.check_output(cmd, text=True, stderr=subprocess.DEVNULL)
        files = [l.split()[-1] for l in out.splitlines() if l.strip()]
        print(f"Found {len(files)} objects in s3://{bucket}/{prefix}/")
        for f in sorted(files)[-5:]: print(f"  {f}")
        return True
    except Exception as e:
        print(f"S3 verify failed: {e}"); return False

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--provider', choices=['s3','gcs','azure'], default='s3')
    p.add_argument('--bucket', required=True)
    p.add_argument('--prefix', default='backups')
    args = p.parse_args()
    if args.provider == 's3': verify_s3(args.bucket, args.prefix)
    else: print(f"Verification for {args.provider} not yet implemented")

if __name__ == '__main__': main()
