#!/bin/bash

# JMeter Stress Testing Script
# This script runs the web stress test to find the breaking point

# Configuration
JMETER_PATH="/usr/local/bin/jmeter"  # Update this path to your JMeter installation
TEST_PLAN="test-plans/web-stress-test.jmx"
RESULT_FILE="results/stress-test-$(date +%Y%m%d_%H%M%S).jtl"
REPORT_DIR="results/reports/stress-test-report-$(date +%Y%m%d_%H%M%S)"
LOG_FILE="results/jmeter-stress-test.log"

# Test parameters (can be overridden)
MAX_THREADS=${1:-500}
RAMP_UP=${2:-300}
DURATION=${3:-900}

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

print_config() {
    echo -e "${BLUE}[CONFIG]${NC} $1"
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
    mkdir -p results/stress-test-results
    print_status "Created result directories"
}

# Display test configuration
display_config() {
    echo ""
    print_config "=== STRESS TEST CONFIGURATION ==="
    print_config "Maximum Threads: $MAX_THREADS"
    print_config "Ramp-up Period: $RAMP_UP seconds ($(($RAMP_UP / 60)) minutes)"
    print_config "Test Duration: $DURATION seconds ($(($DURATION / 60)) minutes)"
    print_config "Test Plan: $TEST_PLAN"
    print_config "Result File: $RESULT_FILE"
    print_config "Report Directory: $REPORT_DIR"
    echo ""
}

# Run JMeter stress test
run_stress_test() {
    print_status "Starting Stress Test..."
    print_warning "This test will gradually increase load to find the breaking point"
    
    # Run JMeter in non-GUI mode with custom parameters
    $JMETER_PATH -n \
        -t "$TEST_PLAN" \
        -l "$RESULT_FILE" \
        -e \
        -o "$REPORT_DIR" \
        -j "$LOG_FILE" \
        -JMAX_THREADS="$MAX_THREADS" \
        -JRAMP_UP="$RAMP_UP" \
        -JDURATION="$DURATION" \
        -Jjmeter.reportgenerator.overall_granularity=60000
    
    # Check if test completed successfully
    if [ $? -eq 0 ]; then
        print_status "Stress test completed successfully!"
        print_status "Results saved to: $RESULT_FILE"
        print_status "HTML report generated at: $REPORT_DIR"
        
        # Open report in browser (macOS)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            print_status "Opening report in browser..."
            open "$REPORT_DIR/index.html"
        fi
        
        # Display detailed analysis
        analyze_stress_results
    else
        print_error "Stress test failed. Check the log file: $LOG_FILE"
        exit 1
    fi
}

# Analyze stress test results
analyze_stress_results() {
    echo ""
    print_status "=== STRESS TEST ANALYSIS ==="
    
    if [ -f "$RESULT_FILE" ]; then
        # Basic statistics
        TOTAL_SAMPLES=$(tail -n +2 "$RESULT_FILE" | wc -l | tr -d ' ')
        SUCCESS_SAMPLES=$(tail -n +2 "$RESULT_FILE" | awk -F',' '$8 == "true"' | wc -l | tr -d ' ')
        ERROR_SAMPLES=$(tail -n +2 "$RESULT_FILE" | awk -F',' '$8 == "false"' | wc -l | tr -d ' ')
        
        if [ $TOTAL_SAMPLES -gt 0 ]; then
            SUCCESS_RATE=$(echo "scale=2; $SUCCESS_SAMPLES * 100 / $TOTAL_SAMPLES" | bc -l)
            ERROR_RATE=$(echo "scale=2; $ERROR_SAMPLES * 100 / $TOTAL_SAMPLES" | bc -l)
        else
            SUCCESS_RATE=0
            ERROR_RATE=0
        fi
        
        echo "Total Samples: $TOTAL_SAMPLES"
        echo "Successful Samples: $SUCCESS_SAMPLES"
        echo "Failed Samples: $ERROR_SAMPLES"
        echo "Success Rate: $SUCCESS_RATE%"
        echo "Error Rate: $ERROR_RATE%"
        
        # Response time analysis
        if command -v awk &> /dev/null && [ $TOTAL_SAMPLES -gt 0 ]; then
            AVG_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' '{sum+=$2; count++} END {if(count>0) print sum/count; else print 0}')
            MIN_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' 'BEGIN{min=999999} {if($2<min) min=$2} END {print min}')
            MAX_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' 'BEGIN{max=0} {if($2>max) max=$2} END {print max}')
            
            echo ""
            echo "Response Time Analysis:"
            echo "  Average: ${AVG_RESPONSE_TIME}ms"
            echo "  Minimum: ${MIN_RESPONSE_TIME}ms"
            echo "  Maximum: ${MAX_RESPONSE_TIME}ms"
        fi
        
        # Throughput calculation (samples per second)
        if [ $TOTAL_SAMPLES -gt 0 ] && [ $DURATION -gt 0 ]; then
            THROUGHPUT=$(echo "scale=2; $TOTAL_SAMPLES / $DURATION" | bc -l)
            echo ""
            echo "Throughput: ${THROUGHPUT} requests/second"
        fi
        
        # Breaking point analysis
        echo ""
        print_status "=== BREAKING POINT ANALYSIS ==="
        
        if (( $(echo "$ERROR_RATE > 5" | bc -l) )); then
            print_warning "High error rate detected ($ERROR_RATE%)"
            print_warning "Breaking point likely reached before $MAX_THREADS concurrent users"
        elif (( $(echo "$ERROR_RATE > 1" | bc -l) )); then
            print_warning "Moderate error rate detected ($ERROR_RATE%)"
            print_warning "System showing stress at $MAX_THREADS concurrent users"
        else
            print_status "Low error rate ($ERROR_RATE%)"
            print_status "System handled $MAX_THREADS concurrent users well"
            print_status "Consider increasing MAX_THREADS to find true breaking point"
        fi
        
        # Response time analysis for breaking point
        if command -v awk &> /dev/null && [ $TOTAL_SAMPLES -gt 0 ]; then
            if (( $(echo "$AVG_RESPONSE_TIME > 5000" | bc -l) )); then
                print_warning "High average response time (${AVG_RESPONSE_TIME}ms)"
                print_warning "Performance degradation detected"
            elif (( $(echo "$AVG_RESPONSE_TIME > 2000" | bc -l) )); then
                print_warning "Elevated response time (${AVG_RESPONSE_TIME}ms)"
                print_warning "System under stress"
            fi
        fi
        
    else
        print_error "Result file not found: $RESULT_FILE"
    fi
    
    echo ""
    print_status "For detailed charts and analysis, open: $REPORT_DIR/index.html"
}

# Usage information
usage() {
    echo "Usage: $0 [MAX_THREADS] [RAMP_UP_SECONDS] [DURATION_SECONDS]"
    echo ""
    echo "Parameters:"
    echo "  MAX_THREADS       Maximum number of concurrent users (default: 500)"
    echo "  RAMP_UP_SECONDS   Time to reach max users in seconds (default: 300)"
    echo "  DURATION_SECONDS  Total test duration in seconds (default: 900)"
    echo ""
    echo "Examples:"
    echo "  $0                    # Use defaults (500 users, 5min ramp-up, 15min duration)"
    echo "  $0 200 120 600       # 200 users, 2min ramp-up, 10min duration"
    echo "  $0 1000 600 1800     # 1000 users, 10min ramp-up, 30min duration"
}

# Main execution
main() {
    echo "=================================================="
    echo "         JMeter Stress Test Runner"
    echo "=================================================="
    
    # Show usage if help requested
    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        usage
        exit 0
    fi
    
    check_jmeter
    create_directories
    display_config
    
    # Confirmation prompt for long-running tests
    if [ $DURATION -gt 600 ]; then
        print_warning "This test will run for $(($DURATION / 60)) minutes"
        read -p "Do you want to continue? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Test cancelled by user"
            exit 0
        fi
    fi
    
    run_stress_test
    
    echo "=================================================="
    print_status "Stress test execution completed!"
    echo "=================================================="
}

# Run the script
main "$@"
