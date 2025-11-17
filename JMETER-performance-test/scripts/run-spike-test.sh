#!/bin/bash

# JMeter Spike Testing Script
# This script runs spike tests to evaluate system behavior during sudden traffic spikes

# Configuration
JMETER_PATH="/usr/local/bin/jmeter"
TEST_PLAN="test-plans/spike-test.jmx"
RESULT_FILE="results/spike-test-$(date +%Y%m%d_%H%M%S).jtl"
REPORT_DIR="results/reports/spike-test-report-$(date +%Y%m%d_%H%M%S)"
LOG_FILE="results/jmeter-spike-test.log"

# Test parameters (can be overridden)
BASELINE_THREADS=${1:-10}
SPIKE_THREADS=${2:-200}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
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

print_phase() {
    echo -e "${PURPLE}[PHASE]${NC} $1"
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
    mkdir -p results/spike-test-results
    print_status "Created result directories"
}

# Display test configuration
display_config() {
    echo ""
    print_config "=== SPIKE TEST CONFIGURATION ==="
    print_config "Baseline Threads: $BASELINE_THREADS users"
    print_config "Spike Threads: $SPIKE_THREADS users"
    print_config "Test Pattern:"
    print_config "  Phase 1: Baseline load for 3 minutes"
    print_config "  Phase 2: Spike to $SPIKE_THREADS users for 2 minutes"
    print_config "  Phase 3: Recovery to baseline for 3 minutes"
    print_config "Test Plan: $TEST_PLAN"
    print_config "Result File: $RESULT_FILE"
    print_config "Report Directory: $REPORT_DIR"
    echo ""
}

# Display test phases
display_test_phases() {
    echo ""
    print_status "=== TEST PHASES ==="
    echo "┌─────────────────────────────────────────────────────────┐"
    echo "│                    Spike Test Timeline                  │"
    echo "├─────────────────────────────────────────────────────────┤"
    echo "│ 0-3 min:   Baseline Load ($BASELINE_THREADS users)                     │"
    echo "│ 3-5 min:   Spike Load ($SPIKE_THREADS users) - STRESS PHASE           │"
    echo "│ 5-8 min:   Recovery Phase ($BASELINE_THREADS users)                    │"
    echo "└─────────────────────────────────────────────────────────┘"
    echo ""
}

# Run JMeter spike test
run_spike_test() {
    print_status "Starting Spike Test..."
    print_warning "This test will simulate sudden traffic spikes to test system resilience"
    
    display_test_phases
    
    # Show real-time phase updates during test
    (
        sleep 5 && print_phase "PHASE 1: Baseline load running..."
        sleep 175 && print_phase "PHASE 2: SPIKE INITIATED - Monitor system closely!"
        sleep 120 && print_phase "PHASE 3: Recovery phase - System should stabilize"
    ) &
    
    # Run JMeter in non-GUI mode with custom parameters
    $JMETER_PATH -n \
        -t "$TEST_PLAN" \
        -l "$RESULT_FILE" \
        -e \
        -o "$REPORT_DIR" \
        -j "$LOG_FILE" \
        -JBASELINE_THREADS="$BASELINE_THREADS" \
        -JSPIKE_THREADS="$SPIKE_THREADS" \
        -Jjmeter.reportgenerator.overall_granularity=30000
    
    # Check if test completed successfully
    if [ $? -eq 0 ]; then
        print_status "Spike test completed successfully!"
        print_status "Results saved to: $RESULT_FILE"
        print_status "HTML report generated at: $REPORT_DIR"
        
        # Open report in browser (macOS)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            print_status "Opening report in browser..."
            open "$REPORT_DIR/index.html"
        fi
        
        # Analyze spike test results
        analyze_spike_results
    else
        print_error "Spike test failed. Check the log file: $LOG_FILE"
        exit 1
    fi
}

# Analyze spike test results
analyze_spike_results() {
    echo ""
    print_status "=== SPIKE TEST ANALYSIS ==="
    
    if [ -f "$RESULT_FILE" ]; then
        # Time-based analysis (split into phases)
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
        
        echo "Overall Test Results:"
        echo "  Total Samples: $TOTAL_SAMPLES"
        echo "  Successful Samples: $SUCCESS_SAMPLES"
        echo "  Failed Samples: $ERROR_SAMPLES"
        echo "  Success Rate: $SUCCESS_RATE%"
        echo "  Error Rate: $ERROR_RATE%"
        
        # Response time analysis
        if command -v awk &> /dev/null && [ $TOTAL_SAMPLES -gt 0 ]; then
            AVG_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' '{sum+=$2; count++} END {if(count>0) print sum/count; else print 0}')
            MIN_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' 'BEGIN{min=999999} {if($2<min && $2>0) min=$2} END {print min}')
            MAX_RESPONSE_TIME=$(tail -n +2 "$RESULT_FILE" | awk -F',' 'BEGIN{max=0} {if($2>max) max=$2} END {print max}')
            
            echo ""
            echo "Response Time Analysis:"
            echo "  Average: ${AVG_RESPONSE_TIME}ms"
            echo "  Minimum: ${MIN_RESPONSE_TIME}ms"
            echo "  Maximum: ${MAX_RESPONSE_TIME}ms"
        fi
        
        echo ""
        print_status "=== SPIKE RESILIENCE ANALYSIS ==="
        
        # Spike resilience assessment
        if (( $(echo "$ERROR_RATE > 10" | bc -l) )); then
            print_error "HIGH IMPACT: Error rate > 10% during spike"
            print_error "System showed poor resilience to traffic spikes"
            echo "Recommendations:"
            echo "  - Implement auto-scaling"
            echo "  - Add circuit breakers"
            echo "  - Optimize resource allocation"
            echo "  - Consider load balancing improvements"
        elif (( $(echo "$ERROR_RATE > 5" | bc -l) )); then
            print_warning "MODERATE IMPACT: Error rate 5-10% during spike"
            print_warning "System handled spike with some degradation"
            echo "Recommendations:"
            echo "  - Fine-tune auto-scaling thresholds"
            echo "  - Monitor resource bottlenecks"
            echo "  - Consider caching strategies"
        elif (( $(echo "$ERROR_RATE > 1" | bc -l) )); then
            print_warning "LOW IMPACT: Error rate 1-5% during spike"
            print_status "System showed good resilience with minor issues"
            echo "Recommendations:"
            echo "  - Monitor long-term trends"
            echo "  - Optimize slow queries identified"
        else
            print_status "EXCELLENT: Error rate < 1%"
            print_status "System demonstrated excellent spike resilience"
            echo "System is well-prepared for traffic spikes"
        fi
        
        # Recovery analysis
        echo ""
        print_status "=== RECOVERY ANALYSIS ==="
        echo "Check the HTML report's 'Response Times Over Time' graph to analyze:"
        echo "  - How quickly response times returned to baseline"
        echo "  - Whether there were any lingering effects"
        echo "  - System stability during recovery phase"
        
    else
        print_error "Result file not found: $RESULT_FILE"
    fi
    
    echo ""
    print_status "For detailed timeline analysis, open: $REPORT_DIR/index.html"
    print_status "Focus on 'Response Times Over Time' and 'Active Threads Over Time' graphs"
}

# Usage information
usage() {
    echo "Usage: $0 [BASELINE_THREADS] [SPIKE_THREADS]"
    echo ""
    echo "Parameters:"
    echo "  BASELINE_THREADS   Number of baseline users (default: 10)"
    echo "  SPIKE_THREADS      Number of users during spike (default: 200)"
    echo ""
    echo "Examples:"
    echo "  $0                 # Use defaults (10 baseline, 200 spike)"
    echo "  $0 20 500          # 20 baseline users, spike to 500"
    echo "  $0 5 100           # 5 baseline users, spike to 100"
    echo ""
    echo "Test Pattern:"
    echo "  1. Baseline load for 3 minutes"
    echo "  2. Sudden spike for 2 minutes" 
    echo "  3. Recovery period for 3 minutes"
    echo ""
    echo "Key Metrics to Monitor:"
    echo "  - Response time during spike"
    echo "  - Error rate increase"
    echo "  - Recovery time to baseline"
    echo "  - System stability post-spike"
}

# Main execution
main() {
    echo "=================================================="
    echo "         JMeter Spike Test Runner"
    echo "=================================================="
    
    # Show usage if help requested
    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        usage
        exit 0
    fi
    
    check_jmeter
    create_directories
    display_config
    
    # Confirmation prompt
    print_warning "This test will create sudden traffic spikes to test system resilience"
    read -p "Do you want to continue? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_status "Test cancelled by user"
        exit 0
    fi
    
    run_spike_test
    
    echo "=================================================="
    print_status "Spike test execution completed!"
    print_status "Review the timeline graphs for spike impact analysis"
    echo "=================================================="
}

# Run the script
main "$@"
