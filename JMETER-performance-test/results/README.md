# Performance Testing Results

This directory contains the results from JMeter performance tests.

## Directory Structure

- `load-test-results/` - Results from load testing
- `stress-test-results/` - Results from stress testing  
- `spike-test-results/` - Results from spike testing
- `endurance-test-results/` - Results from endurance testing
- `reports/` - HTML reports generated from test results

## File Types

- `.jtl` files - Raw test results in CSV format
- `.log` files - JMeter execution logs
- HTML reports - Visual dashboard with charts and statistics

## Analyzing Results

### Key Metrics to Monitor

1. **Response Time**
   - Average response time
   - 90th, 95th, 99th percentile
   - Response time over time

2. **Throughput**
   - Requests per second
   - Bytes per second
   - Transactions per second

3. **Error Rate**
   - Percentage of failed requests
   - Error types and frequencies
   - Error rate over time

4. **Resource Utilization**
   - Memory usage trends
   - CPU utilization
   - Network I/O

### Performance Thresholds

| Metric | Target | Warning | Critical |
|--------|--------|---------|----------|
| Avg Response Time | < 1s | 1-2s | > 2s |
| 95th Percentile | < 2s | 2-3s | > 3s |
| Error Rate | < 0.1% | 0.1-1% | > 1% |
| Throughput | > 100 rps | 50-100 rps | < 50 rps |

### Report Interpretation

#### Load Test Results
- Baseline performance under normal load
- Acceptable response times and error rates
- System stability indicators

#### Stress Test Results  
- Breaking point identification
- Performance degradation patterns
- Error spike analysis

#### Spike Test Results
- System recovery capabilities
- Impact of sudden load increases
- Elasticity and auto-scaling behavior

#### Endurance Test Results
- Memory leak detection
- Performance degradation over time
- Long-term stability assessment

## Sample Analysis Commands

```bash
# Quick statistics from JTL file
awk -F',' 'NR>1 {sum+=$2; count++; if($8=="false") errors++} END {print "Avg RT:", sum/count "ms"; print "Error Rate:", (errors/count)*100"%"}' results.jtl

# Count total samples
tail -n +2 results.jtl | wc -l

# Find slowest requests
tail -n +2 results.jtl | sort -t',' -k2 -nr | head -10
```

## Troubleshooting

### High Response Times
- Check network latency
- Analyze server resource utilization
- Review database query performance
- Examine application logs

### High Error Rates
- Check server logs for exceptions
- Verify test data validity
- Analyze error patterns by time
- Review application configuration

### Memory Leaks (Endurance Tests)
- Monitor heap usage over time
- Check for unclosed connections
- Review object lifecycle management
- Analyze garbage collection patterns
