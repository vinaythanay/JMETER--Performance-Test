#!/bin/bash

# JMeter Endurance Testing Script
# This script runs endurance/soak tests to evaluate long-term system stability

# Configuration
JMETER_PATH="/usr/local/bin/jmeter"
TEST_PLAN="test-plans/endurance-test.jmx"
RESULT_FILE="results/endurance-test-$(date +%Y%m%d_%H%M%S).jtl"
REPORT_DIR="results/reports/endurance-test-report-$(date +%Y%m%d_%H%M%S)"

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

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_title() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}  JMeter Endurance Test Runner  ${NC}"
    echo -e "${BLUE}================================${NC}"
}

# Check if JMeter is installed
check_jmeter() {
    if ! command -v jmeter &> /dev/null; then
        print_error "JMeter is not installed or not in PATH"
        print_status "Please install JMeter using: brew install jmeter"
        exit 1
    fi
    
    print_status "JMeter found: $(which jmeter)"
}

# Check if test plan exists
check_test_plan() {
    if [ ! -f "$TEST_PLAN" ]; then
        print_error "Test plan not found: $TEST_PLAN"
        exit 1
    fi
    
    print_status "Test plan found: $TEST_PLAN"
}

# Create results directory
create_results_dir() {
    mkdir -p results/endurance-test-results
    mkdir -p "$(dirname "$RESULT_FILE")"
    mkdir -p "$REPORT_DIR"
    
    print_status "Results directory created"
}

# Run endurance test
run_endurance_test() {
    print_status "Starting endurance test..."
    print_warning "This test will run for 60 minutes. Please be patient."
    
    # Run JMeter test
    jmeter -n -t "$TEST_PLAN" -l "$RESULT_FILE" -e -o "$REPORT_DIR"
    
    # Check if test completed successfully
    if [ $? -eq 0 ]; then
        print_success "Endurance test completed successfully!"
    else
        print_error "Endurance test failed!"
        exit 1
    fi
}

# Display results
display_results() {
    echo ""
    print_title
    echo ""
    print_status "Test Results Summary:"
    echo "  📊 Result File: $RESULT_FILE"
    echo "  📈 HTML Report: $REPORT_DIR/index.html"
    echo ""
    
    # Count total samples
    if [ -f "$RESULT_FILE" ]; then
        TOTAL_SAMPLES=$(tail -n +2 "$RESULT_FILE" | wc -l | tr -d ' ')
        print_status "Total Samples: $TOTAL_SAMPLES"
        
        # Calculate basic statistics
        if [ "$TOTAL_SAMPLES" -gt 0 ]; then
            SUCCESS_COUNT=$(tail -n +2 "$RESULT_FILE" | awk -F',' '$8 == "true" {count++} END {print count+0}')
            ERROR_COUNT=$((TOTAL_SAMPLES - SUCCESS_COUNT))
            SUCCESS_RATE=$(echo "scale=2; $SUCCESS_COUNT * 100 / $TOTAL_SAMPLES" | bc)
            
            echo "  ✅ Successful: $SUCCESS_COUNT ($SUCCESS_RATE%)"
            echo "  ❌ Failed: $ERROR_COUNT"
        fi
    fi
    
    echo ""
    print_status "Opening HTML report..."
    
    # Open report in default browser (macOS)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open "$REPORT_DIR/index.html"
    else
        print_status "Open this file in your browser: $REPORT_DIR/index.html"
    fi
    
    echo ""
    print_success "Endurance test analysis complete!"
    print_warning "Monitor memory usage trends over the 60-minute test duration"
    print_warning "Look for performance degradation or memory leaks in the reports"
}

# Main execution
main() {
    print_title
    echo ""
    
    check_jmeter
    check_test_plan
    create_results_dir
    run_endurance_test
    display_results
}

# Run main function
main "$@"
