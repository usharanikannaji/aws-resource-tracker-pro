#!/bin/bash

# =====================================================
# AWS Resource Tracker Pro
# Author: Usha Rani
# Description: Production-grade AWS resource monitoring
# Supports: Interactive mode + Cron automation
# =====================================================

set -euo pipefail

# ------------------------------
# Configuration
# ------------------------------
LOG_DIR="/home/ubuntu/logs"
mkdir -p "$LOG_DIR"

LOG_FILE="$LOG_DIR/aws_resource_report_$(date +%Y%m%d_%H%M%S).log"

# Ensure PATH works in cron
export PATH=/usr/local/bin:/usr/bin:/bin

# Auto delete logs older than 7 days
find "$LOG_DIR" -type f -mtime +7 -delete

# Colors (for interactive mode)
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# ------------------------------
# Header
# ------------------------------
print_header() {
    {
        echo "==========================================="
        echo "        AWS RESOURCE TRACKER PRO"
        echo "Report Generated On: $(date)"
        echo "Region: $(aws configure get region 2>/dev/null || echo 'Not Set')"
        echo "==========================================="
        echo ""
    } | tee -a "$LOG_FILE"
}

# ------------------------------
# AWS Authentication Check
# ------------------------------
check_aws_cli() {
    if ! aws sts get-caller-identity >/dev/null 2>&1; then
        echo -e "${RED}❌ AWS CLI not configured properly.${NC}" | tee -a "$LOG_FILE"
        exit 1
    fi
}

# ------------------------------
# EC2 Instances
# ------------------------------
list_ec2() {
    echo "----- EC2 Instances -----" | tee -a "$LOG_FILE"

    instances=$(aws ec2 describe-instances \
        --query 'Reservations[*].Instances[*].InstanceId' \
        --output text 2>>"$LOG_FILE" || true)

    if [[ -z "$instances" ]]; then
        echo "No EC2 instances found." | tee -a "$LOG_FILE"
    else
        echo "$instances" | tee -a "$LOG_FILE"
        echo "Total EC2 Instances: $(echo "$instances" | wc -w)" | tee -a "$LOG_FILE"
    fi
    echo "" | tee -a "$LOG_FILE"
}

# ------------------------------
# S3 Buckets
# ------------------------------
list_s3() {
    echo "----- S3 Buckets -----" | tee -a "$LOG_FILE"

    buckets=$(aws s3 ls 2>>"$LOG_FILE" || true)

    if [[ -z "$buckets" ]]; then
        echo "No S3 buckets found." | tee -a "$LOG_FILE"
    else
        echo "$buckets" | tee -a "$LOG_FILE"
        echo "Total Buckets: $(echo "$buckets" | wc -l)" | tee -a "$LOG_FILE"
    fi
    echo "" | tee -a "$LOG_FILE"
}

# ------------------------------
# IAM Users
# ------------------------------
list_iam() {
    echo "----- IAM Users -----" | tee -a "$LOG_FILE"

    users=$(aws iam list-users \
        --query 'Users[*].UserName' \
        --output text 2>>"$LOG_FILE" || true)

    if [[ -z "$users" ]]; then
        echo "No IAM users found." | tee -a "$LOG_FILE"
    else
        echo "$users" | tee -a "$LOG_FILE"
        echo "Total IAM Users: $(echo "$users" | wc -w)" | tee -a "$LOG_FILE"
    fi
    echo "" | tee -a "$LOG_FILE"
}

# ------------------------------
# Lambda Functions
# ------------------------------
list_lambda() {
    echo "----- Lambda Functions -----" | tee -a "$LOG_FILE"

    lambdas=$(aws lambda list-functions \
        --query 'Functions[*].FunctionName' \
        --output text 2>>"$LOG_FILE" || true)

    if [[ -z "$lambdas" ]]; then
        echo "No Lambda functions found." | tee -a "$LOG_FILE"
    else
        echo "$lambdas" | tee -a "$LOG_FILE"
        echo "Total Lambda Functions: $(echo "$lambdas" | wc -w)" | tee -a "$LOG_FILE"
    fi
    echo "" | tee -a "$LOG_FILE"
}

# ------------------------------
# Menu (Interactive Mode)
# ------------------------------
show_menu() {
    echo -e "${YELLOW}Select an option:${NC}"
    echo "1) List EC2"
    echo "2) List S3"
    echo "3) List IAM Users"
    echo "4) List Lambda"
    echo "5) List ALL"
    echo "6) Exit"
}

# ------------------------------
# Automatic Mode (for Cron)
# Usage: ./script.sh all
# ------------------------------
if [[ "${1:-}" == "all" ]]; then
    check_aws_cli
    print_header
    list_ec2
    list_s3
    list_iam
    list_lambda
    exit 0
fi

# ------------------------------
# Interactive Mode
# ------------------------------
check_aws_cli
print_header

while true; do
    show_menu
    read -rp "Enter choice: " choice

    case $choice in
        1) list_ec2 ;;
        2) list_s3 ;;
        3) list_iam ;;
        4) list_lambda ;;
        5)
            list_ec2
            list_s3
            list_iam
            list_lambda
            ;;
        6)
            echo -e "${GREEN}Exiting...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option.${NC}"
            ;;
    esac
done
