#!/bin/bash

# JMeter Load Testing Script
# This script runs the API load test and generates HTML reports

# Configuration
JMETER_PATH="/usr/local/bin/jmeter"  # Update this path to your JMeter installation
TEST_PLAN="test-plans/api-load-test.jmx"
RESULT_FILE="results/load-test-$(date +%Y%m%d_%H%M%S).jtl"
REPORT_DIR="results/reports/load-test-report-$(date +%Y%m%d_%H%M%S)"
LOG_FILE="results/jmeter-load-test.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

# Create necessary directories
create_directories() {
    mkdir -p results/reports
    mkdir -p results/load-test-results
    print_status "Created result directories"
}

# Run JMeter test
run_load_test() {
    print_status "Starting Load Test..."
    print_status "Test Plan: $TEST_PLAN"
    print_status "Result File: $RESULT_FILE"
    print_status "Report Directory: $REPORT_DIR"
    
    # Run JMeter in non-GUI mode
    $JMETER_PATH -n \
        -t "$TEST_PLAN" \
        -l "$RESULT_FILE" \
        -e \
        -o "$REPORT_DIR" \
        -j "$LOG_FILE" \
        -Jjmeter.reportgenerator.overall_granularity=60000
    
    # Check if test completed successfully
    if [ $? -eq 0 ]; then
        print_status "Load test completed successfully!"
        print_status "Results saved to: $RESULT_FILE"
        print_status "HTML report generated at: $REPORT_DIR"
        
        # Open report in browser (macOS)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            print_status "Opening report in browser..."
            open "$REPORT_DIR/index.html"
        fi
        
        # Display quick summary
        display_summary
    else
        print_error "Load test failed. Check the log file: $LOG_FILE"
        exit 1
    fi
}

# Display quick test summary
display_summary() {
    echo ""
    print_status "=== QUICK SUMMARY ==="
    
    if [ -f "$RESULT_FILE" ]; then
        # Count total samples
        TOTAL_SAMPLES=$(tail -n +2 "$RESULT_FILE" | wc -l | tr -d ' ')
        
        # Count successful samples (HTTP 200-299)
        SUCCESS_SAMPLES=$(tail -n +2 "$RESULT_FILE" | awk -F',' '$8 == "true"' | wc -l | tr -d ' ')
        
        # Calculate success rate
        if [ $TOTAL_SAMPLES -gt 0 ]; then
            SUCCESS_RATE=$(echo "scale=2; $SUCCESS_SAMPLES * 100 / $TOTAL_SAMPLES" | bc -l)
        else
            SUCCESS_RATE=0
        fi
        
        echo "Total Samples: $TOTAL_SAMPLES"
        echo "Successful Samples: $SUCCESS_SAMPLES"
        echo "Success Rate: $SUCCESS_RATE%"
        
        # Average response time
        if command -v awk &> /dev/null; then
            AVG_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' '{sum+=$2; count++} END {if(count>0) print sum/count; else print 0}')
            echo "Average Response Time: ${AVG_RESPONSE_TIME}ms"
        fi
    fi
    
    echo ""
    print_status "For detailed analysis, open: $REPORT_DIR/index.html"
}

# Main execution
main() {
    echo "=================================================="
    echo "           JMeter Load Test Runner"
    echo "=================================================="
    
    check_jmeter
    create_directories
    run_load_test
    
    echo "=================================================="
    print_status "Load test execution completed!"
    echo "=================================================="
}

# Run the script
main "$@"
