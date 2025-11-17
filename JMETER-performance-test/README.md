# JMeter Web Performance Testing Portfolio

This project contains performance testing scripts using Apache JMeter for various testing scenarios. This portfolio demonstrates comprehensive capabilities in designing and executing performance tests.

## 📋 Table of Contents

- [Installation](#installation)
- [Project Structure](#project-structure)
- [Test Scenarios](#test-scenarios)
- [How to Run](#how-to-run)
- [Test Results](#test-results)
- [Understanding Test Reports](#understanding-test-reports)
- [Technologies](#technologies)

## 🚀 Installation

### Prerequisites

- Java 8 or higher
- Apache JMeter 5.5 or higher

### Download JMeter

```bash
# Download JMeter
wget https://downloads.apache.org//jmeter/binaries/apache-jmeter-5.6.3.zip
unzip apache-jmeter-5.6.3.zip
cd apache-jmeter-5.6.3/bin
```

## 📁 Project Structure

```
jmeter-web-performance-test/
├── test-plans/
│   ├── api-load-test.jmx           # Load testing for API
│   ├── web-stress-test.jmx         # Stress testing for web application
│   ├── spike-test.jmx              # Spike testing
│   └── endurance-test.jmx          # Endurance/Soak testing
├── test-data/
│   ├── user-credentials.csv        # User data for testing
│   └── test-scenarios.csv          # Testing scenarios
├── results/
│   ├── load-test-results/          # Load testing results
│   ├── stress-test-results/        # Stress testing results
│   └── reports/                    # HTML reports
├── scripts/
│   ├── run-load-test.sh           # Script to run load test
│   ├── run-stress-test.sh         # Script to run stress test
│   ├── run-spike-test.sh          # Script to run spike test
│   ├── run-endurance-test.sh      # Script to run endurance test
│   └── generate-report.sh         # Script to generate report
└── README.md
```

## 🧪 Test Scenarios

### 1. Load Testing (api-load-test.jmx)

- **Purpose**: Test application performance under normal load conditions
- **Virtual Users**: 50-100 users
- **Duration**: 10 minutes
- **Ramp-up**: 2 minutes
- **Target**: API endpoints

### 2. Stress Testing (web-stress-test.jmx)

- **Purpose**: Determine application breaking point
- **Virtual Users**: 200-500 users
- **Duration**: 15 minutes
- **Ramp-up**: 5 minutes
- **Target**: Web application

### 3. Spike Testing (spike-test.jmx)

- **Purpose**: Test handling of sudden traffic spikes
- **Virtual Users**: 10 → 200 → 10 users
- **Duration**: 10 minutes
- **Pattern**: Sudden spike and recovery

### 4. Endurance Testing (endurance-test.jmx)

- **Purpose**: Test long-term stability
- **Virtual Users**: 50 users
- **Duration**: 60 minutes
- **Focus**: Memory leaks, performance degradation

## 🏃‍♂️ How to Run

### Running Tests via GUI

```bash
# Open JMeter GUI
./jmeter.sh

# Load test plan from test-plans/ folder
# Run test and view results in View Results Tree
```

### Running Tests via Command Line

```bash
# Load Test
./scripts/run-load-test.sh

# Stress Test
./scripts/run-stress-test.sh

# Spike Test
./scripts/run-spike-test.sh

# Endurance Test
./scripts/run-endurance-test.sh

# Generate HTML Report
./scripts/generate-report.sh
```

### Command Line Details

```bash
# Example of running load test
jmeter -n -t test-plans/api-load-test.jmx -l results/load-test-results.jtl -e -o results/reports/load-test-report/

# Parameters:
# -n: non-GUI mode
# -t: test plan file
# -l: result file (.jtl)
# -e: generate report
# -o: output folder for report
```

## 📊 Test Results

<img width="1439" height="896" alt="jmeter-performance-report" src="https://github.com/vinaythanay/JMETER--Performance-Test/blob/main/JMETER-performance-test/performance-test.png" />

### Metrics Monitored

- **Response Time**: Average, 90th, 95th, 99th percentile
- **Throughput**: Requests per second
- **Error Rate**: Percentage of failed requests
- **Resource Utilization**: CPU, Memory, Network

### Acceptance Criteria

- Response time < 2 seconds for 95% of requests
- Error rate < 1%
- Minimum throughput of 100 requests/second
- No memory leaks during endurance test

## 🛠 Technologies

- **Apache JMeter 5.6**: Performance testing tool
- **Java**: Runtime environment
- **CSV**: Test data format
- **HTML**: Report generation
- **Shell Scripts**: Automation scripts

## 🎯 Test Applications

Tests are performed against:

- **JSONPlaceholder API** (https://jsonplaceholder.typicode.com/)
- **HTTPBin** (https://httpbin.org/)
- **ReqRes API** (https://reqres.in/)

## 📈 Sample Results

### Load Test Results

- Average Response Time: 245ms
- 95th Percentile: 890ms
- Throughput: 245.6 req/sec
- Error Rate: 0.12%

### Stress Test Results

- Breaking Point: 350 concurrent users
- Max Response Time: 5.2 seconds
- Error Rate at Peak: 2.8%

## 📊 Understanding Test Reports

### HTML Report Structure

After running tests, JMeter generates comprehensive HTML reports with multiple sections:

#### 1. **Dashboard Overview**

- **Test Summary**: Total samples, success rate, error rate
- **APDEX (Application Performance Index)**: User satisfaction score
- **Statistics**: Key metrics at a glance
- **Error Rate Over Time**: Visual trend of failures

#### 2. **Charts Section**

- **Response Times Over Time**: Performance trends during test execution
- **Active Threads Over Time**: User load visualization
- **Bytes Throughput Over Time**: Data transfer rates
- **Latencies Over Time**: Network latency trends
- **Connect Time Over Time**: Connection establishment performance

#### 3. **Statistics Table**

Detailed metrics for each HTTP request:

- **Sample Count**: Number of executions
- **Average/Min/Max**: Response time statistics
- **Std. Dev**: Response time consistency
- **Error %**: Failure rate per request
- **Throughput**: Requests per second
- **Received/Sent KB/sec**: Data transfer rates

#### 4. **Error Analysis**

- **Errors**: Complete list of all failures
- **Top 5 Errors by Sampler**: Most frequent failures
- **Error Details**: Stack traces and error messages

### Report Access Methods

#### Method 1: Automatic Report Generation

```bash
# Reports are automatically generated when using scripts
./scripts/run-load-test.sh
# Opens browser automatically on macOS
```

#### Method 2: Generate from Existing Results

```bash
# Generate report from .jtl file
./scripts/generate-report.sh
# Select from available result files
```

#### Method 3: Manual JMeter Command

```bash
# Generate HTML report manually
jmeter -g results/load-test-20241201_143022.jtl -o results/reports/my-report/
```

### Key Performance Indicators (KPIs)

#### Response Time Analysis

- **Average Response Time**: Overall system performance
- **90th Percentile**: 90% of users experience this or better
- **95th Percentile**: Performance experienced by most users
- **99th Percentile**: Worst-case scenarios for most users

#### Throughput Metrics

- **Requests/Second**: System capacity
- **Transactions/Second**: Business operation rate
- **Bytes/Second**: Network utilization

#### Error Analysis

- **Error Rate %**: System reliability
- **Error Distribution**: Failure patterns
- **Error Types**: Root cause analysis

### Sample Report Interpretation

#### ✅ Good Performance Indicators

```
Average Response Time: < 1 second
95th Percentile: < 2 seconds
Error Rate: < 1%
Throughput: > Target capacity
```

#### ⚠️ Warning Signs

```
Average Response Time: 1-3 seconds
95th Percentile: 2-5 seconds
Error Rate: 1-5%
Declining throughput over time
```

#### ❌ Performance Issues

```
Average Response Time: > 3 seconds
95th Percentile: > 5 seconds
Error Rate: > 5%
Memory leaks (increasing response time)
```

### Report File Locations

```
results/
├── reports/
│   ├── load-test-report-20241201_143022/
│   │   ├── index.html              # Main dashboard
│   │   ├── content/
│   │   │   ├── js/dashboard.js     # Interactive charts
│   │   │   └── css/dashboard.css   # Styling
│   │   └── statistics.json         # Raw data
│   ├── stress-test-report-20241201_150000/
│   └── spike-test-report-20241201_153000/
```

### Report Sharing and Analysis

#### For Stakeholders

- Share `index.html` file or host on web server
- Focus on Dashboard and key metrics
- Provide executive summary with KPIs

#### For Technical Teams

- Analyze detailed statistics tables
- Review error logs and patterns
- Examine resource utilization trends
- Compare multiple test runs

#### For Performance Optimization

- Identify slowest requests
- Analyze error spike patterns
- Monitor resource bottlenecks
- Track improvement over time

> 📖 **For detailed report examples and analysis guide, see [TEST_REPORTS.md](TEST_REPORTS.md)**

## 🔧 Customization

### Editing Test Parameters

1. Open .jmx files in JMeter GUI
2. Modify Thread Group properties:
   - Number of Threads (Virtual Users)
   - Ramp-up Period
   - Loop Count or Duration
3. Update HTTP Request samplers according to target application

### Adding Test Data

1. Edit CSV files in `test-data/` folder
2. Update CSV Data Set Config in test plan
3. Reference variables in HTTP requests

## 🤝 Contributing

1. Fork repository
2. Create feature branch (`git checkout -b feature/new-test-scenario`)
3. Commit changes (`git commit -am 'Add new test scenario'`)
4. Push to branch (`git push origin feature/new-test-scenario`)
5. Create Pull Request

## ‍💻 Author

**Aditya Dwi Cahyono**

- GitHub: [@vinaythanay](https://github.com/vinaythanay)
- LinkedIn: [Agathamudi Vinay Kumar](https://www.linkedin.com/in/agathamudi-vinay-kumar-0677a4235/)

---

*Performance testing is not just about finding bottlenecks, it's about understanding your application's behavior under various conditions.*
