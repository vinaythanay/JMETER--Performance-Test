# JMeter Performance Testing Configuration

## Test Configuration Files

This directory contains configuration files and test data for JMeter performance tests.

### Files Description

#### user-credentials.csv
Sample user credentials for authentication testing:
- Contains username, password, email, and user ID
- Used for login and user-specific operations
- Supports data-driven testing scenarios

**Usage in JMeter:**
1. Add CSV Data Set Config element
2. Set filename to: `test-data/user-credentials.csv`
3. Configure variable names: `username,password,email,userId`
4. Set sharing mode as needed (All threads, Current thread group, etc.)

#### test-scenarios.csv  
Predefined test scenarios with expected performance criteria:
- Endpoint definitions with expected response times
- Priority levels for different operations
- Used for dynamic test plan generation

**Usage:**
- Reference scenarios in test plans
- Use for automated SLA validation
- Generate reports based on scenario priorities

### Data Configuration Best Practices

1. **CSV File Format**
   - Use UTF-8 encoding
   - Include headers in first row
   - Escape special characters properly
   - Use consistent delimiters

2. **Variable Naming**
   - Use descriptive variable names
   - Follow camelCase convention
   - Avoid reserved JMeter keywords

3. **Data Volume**
   - Ensure sufficient test data for concurrent users
   - Use unique data to avoid conflicts
   - Consider data cleanup after tests

4. **Security**
   - Use dummy/test credentials only
   - Avoid production data in test files
   - Sanitize sensitive information

### Customizing Test Data

#### Adding New Users
```csv
username,password,email,userId
newuser1,testpass123,newuser1@test.com,301
newuser2,testpass456,newuser2@test.com,302
```

#### Adding New Scenarios
```csv
scenario,endpoint,method,expected_response_time,priority
new_feature,/api/v2/feature,GET,300,high
bulk_operation,/api/bulk,POST,2000,medium
```

### Environment-Specific Data

For different environments, create separate CSV files:
- `user-credentials-dev.csv`
- `user-credentials-staging.csv`
- `user-credentials-prod.csv`

Update JMeter test plans to reference appropriate files based on target environment.

## Integration with Test Plans

### CSV Data Set Config Parameters
- **Filename**: Path to CSV file
- **Variable Names**: Comma-separated list matching CSV headers
- **Delimiter**: Usually comma (,)
- **Allow quoted data**: True if data contains commas
- **Recycle on EOF**: True to reuse data when reaching end
- **Stop thread on EOF**: False to continue with last values
- **Sharing mode**: Configure based on test requirements

### Example JMeter Configuration
```xml
<CSVDataSet guiclass="testBeanGUI" testclass="CSVDataSet" testname="User Data">
  <stringProp name="filename">test-data/user-credentials.csv</stringProp>
  <stringProp name="variableNames">username,password,email,userId</stringProp>
  <stringProp name="delimiter">,</stringProp>
  <boolProp name="quotedData">true</boolProp>
  <boolProp name="recycle">true</boolProp>
  <boolProp name="stopThread">false</boolProp>
  <stringProp name="shareMode">shareMode.all</stringProp>
</CSVDataSet>
```
