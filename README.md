# AWS Resource Tracker Pro

A production-ready Bash automation tool to monitor AWS resources.

## Features

- List EC2 instances
- List S3 buckets
- List IAM users
- List Lambda functions
- Generate timestamped reports
- Cron automation support
- Error handling

## Technologies Used

- Bash
- AWS CLI
- Cron
- Linux

## How It Works

The script interacts with AWS APIs using AWS CLI and generates structured reports for auditing and monitoring purposes.

## Setup

1. Install AWS CLI
2. Configure credentials
3. Make script executable:
   chmod +x aws_resource_tracker_pro.sh
4. Run:
   ./aws_resource_tracker_pro.sh

## Automation

Add cron job:

0 */6 * * * /home/ubuntu/aws_resource_tracker_pro.sh all >> cron.log 2>&1
