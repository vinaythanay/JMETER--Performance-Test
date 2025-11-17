#!/bin/bash

# JMeter HTML Report Generator
# This script generates HTML reports from existing JTL result files

# Configuration
JMETER_PATH="/usr/local/bin/jmeter"
RESULTS_DIR="results"
REPORTS_DIR="results/reports"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if JMeter is installed
check_jmeter() {
    if command -v jmeter &> /dev/null; then
        JMETER_PATH="jmeter"
        print_status "JMeter found in PATH"
    elif [ -f "$JMETER_PATH" ]; then
        print_status "JMeter found at $JMETER_PATH"
    else
        print_error "JMeter not found. Please install JMeter or update JMETER_PATH in this script."
        echo "Download from: https://jmeter.apache.org/download_jmeter.cgi"
        exit 1
    fi
}

# List available JTL files
list_jtl_files() {
    echo "Available JTL result files:"
    echo "=========================="
    
    if ls "$RESULTS_DIR"/*.jtl 1> /dev/null 2>&1; then
        ls -la "$RESULTS_DIR"/*.jtl | awk '{print NR ". " $9 " (" $5 " bytes, " $6 " " $7 " " $8 ")"}'
        return 0
    else
        print_warning "No JTL files found in $RESULTS_DIR directory"
        return 1
    fi
}

# Select JTL file
select_jtl_file() {
    if [ -n "$1" ]; then
        # File path provided as argument
        if [ -f "$1" ]; then
            JTL_FILE="$1"
            print_status "Using provided JTL file: $JTL_FILE"
        else
            print_error "File not found: $1"
            exit 1
        fi
    else
        # Interactive selection
        if ! list_jtl_files; then
            print_error "No JTL files available for report generation"
            exit 1
        fi
        
        echo ""
        read -p "Enter the number of the JTL file to generate report for: " file_number
        
        if [[ "$file_number" =~ ^[0-9]+$ ]]; then
            JTL_FILE=$(ls "$RESULTS_DIR"/*.jtl | sed -n "${file_number}p")
            if [ -n "$JTL_FILE" ]; then
                print_status "Selected: $JTL_FILE"
            else
                print_error "Invalid file number"
                exit 1
            fi
        else
            print_error "Please enter a valid number"
            exit 1
        fi
    fi
}

# Generate HTML report
generate_html_report() {
    # Create report directory name based on JTL filename
    JTL_BASENAME=$(basename "$JTL_FILE" .jtl)
    REPORT_DIR="$REPORTS_DIR/${JTL_BASENAME}-html-report-$(date +%Y%m%d_%H%M%S)"
    
    print_status "Generating HTML report..."
    print_status "Source JTL: $JTL_FILE"
    print_status "Report Directory: $REPORT_DIR"
    
    # Create report directory
    mkdir -p "$REPORT_DIR"
    
    # Generate HTML report using JMeter
    $JMETER_PATH -g "$JTL_FILE" -o "$REPORT_DIR"
    
    if [ $? -eq 0 ]; then
        print_status "HTML report generated successfully!"
        print_status "Report location: $REPORT_DIR"
        
        # Open report in browser (macOS)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            print_status "Opening report in browser..."
            open "$REPORT_DIR/index.html"
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            # Linux
            if command -v xdg-open &> /dev/null; then
                xdg-open "$REPORT_DIR/index.html"
            fi
        fi
        
        # Display report summary
        display_report_info
        
    else
        print_error "Failed to generate HTML report"
        print_error "Check if the JTL file is valid and not corrupted"
        exit 1
    fi
}

# Display report information
display_report_info() {
    echo ""
    print_status "=== REPORT INFORMATION ==="
    
    if [ -f "$REPORT_DIR/index.html" ]; then
        echo "Main Report: $REPORT_DIR/index.html"
        echo ""
        echo "Report Sections:"
        echo "  - Dashboard: Overview of test results"
        echo "  - Charts: Response times, throughput, errors over time"
        echo "  - Statistics: Detailed statistics per request"
        echo "  - Error: Error analysis and details"
        echo "  - Top 5 Errors: Most frequent errors"
        echo ""
        
        # Count total lines in JTL (excluding header)
        if [ -f "$JTL_FILE" ]; then
            TOTAL_SAMPLES=$(tail -n +2 "$JTL_FILE" | wc -l | tr -d ' ')
            echo "Total Samples in Report: $TOTAL_SAMPLES"
        fi
        
        # Report file size
        REPORT_SIZE=$(du -sh "$REPORT_DIR" | cut -f1)
        echo "Report Size: $REPORT_SIZE"
        
    else
        print_error "Report index.html not found"
    fi
}

# Compare multiple reports
compare_reports() {
    print_status "=== REPORT COMPARISON ==="
    
    echo "Available HTML reports:"
    ls -la "$REPORTS_DIR" | grep "html-report" | awk '{print NR ". " $9 " (" $6 " " $7 " " $8 ")"}'
    
    echo ""
    echo "To compare reports:"
    echo "1. Open multiple reports in different browser tabs"
    echo "2. Compare key metrics:"
    echo "   - Average Response Time"
    echo "   - 90th Percentile Response Time"
    echo "   - Throughput (requests/sec)"
    echo "   - Error Rate (%)"
    echo "   - Total Samples"
}

# Clean old reports
clean_old_reports() {
    print_status "Cleaning reports older than 30 days..."
    
    if [ -d "$REPORTS_DIR" ]; then
        find "$REPORTS_DIR" -type d -name "*html-report*" -mtime +30 -exec rm -rf {} \; 2>/dev/null
        print_status "Old reports cleaned"
    fi
}

# Usage information
usage() {
    echo "Usage: $0 [JTL_FILE]"
    echo ""
    echo "Options:"
    echo "  JTL_FILE    Path to JTL result file (optional, interactive selection if not provided)"
    echo ""
    echo "Commands:"
    echo "  $0                    # Interactive JTL file selection"
    echo "  $0 results/test.jtl   # Generate report for specific JTL file"
    echo "  $0 --list            # List available JTL files"
    echo "  $0 --compare         # Show report comparison guide"
    echo "  $0 --clean           # Clean old reports (>30 days)"
    echo ""
    echo "Examples:"
    echo "  $0 results/load-test-20231201_143022.jtl"
    echo "  $0 results/stress-test-20231201_150000.jtl"
}

# Main execution
main() {
    echo "=================================================="
    echo "        JMeter HTML Report Generator"
    echo "=================================================="
    
    # Handle command line options
    case "$1" in
        "-h"|"--help")
            usage
            exit 0
            ;;
        "--list")
            list_jtl_files
            exit 0
            ;;
        "--compare")
            compare_reports
            exit 0
            ;;
        "--clean")
            clean_old_reports
            exit 0
            ;;
    esac
    
    # Create directories if they don't exist
    mkdir -p "$RESULTS_DIR"
    mkdir -p "$REPORTS_DIR"
    
    check_jmeter
    select_jtl_file "$1"
    generate_html_report
    
    echo ""
    echo "=================================================="
    print_status "HTML report generation completed!"
    echo "=================================================="
}

# Run the script
main "$@"
