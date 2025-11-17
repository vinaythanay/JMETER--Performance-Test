# Test Report Examples

This document shows examples of what JMeter test reports look like and how to interpret them.

## 📊 Sample Test Report Dashboard

### Load Test Report Example

```
==================== JMETER TEST RESULTS ====================
Test Name: API Load Test
Start Time: 2024-12-01 14:30:22
End Time: 2024-12-01 14:40:22
Duration: 10 minutes
=============================================================

SUMMARY STATISTICS:
┌─────────────────────┬─────────┬─────────┬──────────┬─────────┐
│ Label               │ Samples │ Average │ Min      │ Max     │
├─────────────────────┼─────────┼─────────┼──────────┼─────────┤
│ GET - All Posts     │ 2,456   │ 245ms   │ 156ms    │ 1,203ms │
│ GET - Single Post   │ 2,234   │ 198ms   │ 134ms    │ 987ms   │
│ POST - Create Post  │ 1,123   │ 312ms   │ 201ms    │ 1,456ms │
│ TOTAL              │ 5,813   │ 251ms   │ 134ms    │ 1,456ms │
└─────────────────────┴─────────┴─────────┴──────────┴─────────┘

KEY PERFORMANCE INDICATORS:
• Total Samples: 5,813
• Success Rate: 99.8%
• Error Rate: 0.2%
• Average Response Time: 251ms
• 90th Percentile: 445ms
• 95th Percentile: 612ms
• Throughput: 9.7 req/sec
```

### Stress Test Report Example

```
=================== STRESS TEST RESULTS ===================
Test Name: Web Stress Test
Max Users: 500
Ramp-up: 5 minutes
Duration: 15 minutes
==========================================================

BREAKING POINT ANALYSIS:
┌──────────────┬─────────────┬─────────────┬──────────────┐
│ User Load    │ Avg Resp.   │ Error Rate  │ Throughput   │
├──────────────┼─────────────┼─────────────┼──────────────┤
│ 0-100 users  │ 234ms       │ 0.1%        │ 45.2 req/s  │
│ 100-200      │ 389ms       │ 0.8%        │ 78.5 req/s  │
│ 200-300      │ 567ms       │ 2.1%        │ 102.3 req/s │
│ 300-400      │ 1,234ms     │ 5.8%        │ 89.7 req/s  │
│ 400-500      │ 2,456ms     │ 12.4%       │ 67.2 req/s  │
└──────────────┴─────────────┴─────────────┴──────────────┘

🔴 BREAKING POINT IDENTIFIED: ~350 concurrent users
```

### Error Analysis Example

```
=================== ERROR ANALYSIS ===================
Total Errors: 156 (2.68% of total samples)

TOP 5 ERRORS:
1. HTTP 500 - Internal Server Error (89 occurrences)
   └─ Peak at 14:35:45 during max load
   
2. HTTP 503 - Service Unavailable (34 occurrences)
   └─ Server overload during stress phase
   
3. Connection Timeout (21 occurrences)
   └─ Network congestion at high load
   
4. HTTP 502 - Bad Gateway (8 occurrences)
   └─ Load balancer issues
   
5. HTTP 429 - Too Many Requests (4 occurrences)
   └─ Rate limiting activated
```

## 🎯 How to Access Your Reports

### 1. After Running Scripts
```bash
# Run any test script
./scripts/run-load-test.sh

# Report automatically opens in browser
# Location: results/reports/load-test-report-YYYYMMDD_HHMMSS/index.html
```

### 2. Manual Report Generation
```bash
# Generate from existing .jtl file
./scripts/generate-report.sh

# Select from available result files:
Available JTL result files:
==========================
1. results/load-test-20241201_143022.jtl (2.3 MB, Dec 1 14:30)
2. results/stress-test-20241201_150000.jtl (4.7 MB, Dec 1 15:00)
3. results/spike-test-20241201_153000.jtl (1.8 MB, Dec 1 15:30)

Enter the number of the JTL file to generate report for: 1
```

### 3. Direct Browser Access
```bash
# Navigate to reports directory
cd results/reports/

# Open any report
open load-test-report-20241201_143022/index.html
```

## 📈 Report Sections Explained

### Dashboard Tab
- **Test Summary**: High-level overview
- **APDEX Score**: User satisfaction metric (0-1 scale)
- **Statistics**: Key performance indicators
- **Charts**: Visual performance trends

### Charts Tab
- **Response Times Over Time**: Performance throughout test
- **Active Threads Over Time**: User load visualization  
- **Throughput Over Time**: Capacity trends
- **Response Times vs Threads**: Load impact analysis

### Statistics Tab
- **Detailed Request Analysis**: Per-endpoint metrics
- **Percentile Distribution**: Response time distribution
- **Error Statistics**: Failure analysis by request

### Errors Tab
- **Error List**: All failures with timestamps
- **Error Rate Over Time**: Failure trends
- **Top Errors**: Most frequent issues

## 🔍 What to Look For

### Performance Red Flags
- ⚠️ **Increasing Response Times**: System degradation
- ⚠️ **High Error Rates**: System instability  
- ⚠️ **Decreasing Throughput**: Capacity limits reached
- ⚠️ **Memory Growth**: Potential memory leaks

### Good Performance Indicators
- ✅ **Stable Response Times**: Consistent performance
- ✅ **Low Error Rates**: System reliability
- ✅ **Scaling Throughput**: Good capacity handling
- ✅ **Quick Recovery**: Resilience after spikes

## 💡 Tips for Report Analysis

### 1. Compare Multiple Runs
```bash
# Generate reports for different test runs
# Compare performance trends over time
# Identify improvement or degradation patterns
```

### 2. Focus on Percentiles
```bash
# Don't just look at averages
# 95th percentile shows real user experience
# 99th percentile identifies worst-case scenarios
```

### 3. Correlate with System Metrics
```bash
# Match JMeter results with:
# - Server CPU/Memory usage
# - Database performance
# - Network utilization
```

### 4. Business Impact Analysis
```bash
# Translate technical metrics to business impact:
# - User experience quality
# - Revenue impact of slowdowns
# - SLA compliance status
```
