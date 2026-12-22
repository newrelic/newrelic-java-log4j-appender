<a href="https://opensource.newrelic.com/oss-category/#community-project"><picture><source media="(prefers-color-scheme: dark)" srcset="https://github.com/newrelic/opensource-website/raw/main/src/images/categories/dark/Community_Project.png"><source media="(prefers-color-scheme: light)" srcset="https://github.com/newrelic/opensource-website/raw/main/src/images/categories/Community_Project.png"><img alt="New Relic Open Source community project banner." src="https://github.com/newrelic/opensource-website/raw/main/src/images/categories/Community_Project.png"></picture></a>

![GitHub forks](https://img.shields.io/github/forks/newrelic/newrelic-java-log4j-appender?style=social)
![GitHub stars](https://img.shields.io/github/stars/newrelic/newrelic-java-log4j-appender?style=social)
![GitHub watchers](https://img.shields.io/github/watchers/newrelic/newrelic-java-log4j-appender?style=social)

![GitHub all releases](https://img.shields.io/github/downloads/newrelic/newrelic-java-log4j-appender/total)
![GitHub release (latest by date)](https://img.shields.io/github/v/release/newrelic/newrelic-java-log4j-appender)
![GitHub last commit](https://img.shields.io/github/last-commit/newrelic/newrelic-java-log4j-appender)
![GitHub Release Date](https://img.shields.io/github/release-date/newrelic/newrelic-java-log4j-appender)


![GitHub issues](https://img.shields.io/github/issues/newrelic/newrelic-java-log4j-appender)
![GitHub issues closed](https://img.shields.io/github/issues-closed/newrelic/newrelic-java-log4j-appender)
![GitHub pull requests](https://img.shields.io/github/issues-pr/newrelic/newrelic-java-log4j-appender)
![GitHub pull requests closed](https://img.shields.io/github/issues-pr-closed/newrelic/newrelic-java-log4j-appender)


# New Relic Log4j2 Appender

A custom Log4j2 appender that sends logs to New Relic. This appender supports both plain text log messages and JSON log objects.

## Installation

Add the library to your project using Maven Central:

```xml
<dependency>
    <groupId>com.newrelic.labs</groupId>
    <artifactId>custom-log4j2-appender</artifactId>
    <version>1.1.15</version>
</dependency>
```

Or, if using a locally built JAR file:

```xml
<dependency>
    <groupId>com.newrelic.labs</groupId>
    <artifactId>custom-log4j2-appender</artifactId>
    <version>1.1.15</version>
    <scope>system</scope>
    <systemPath>${project.basedir}/src/main/resources/custom-log4j2-appender.jar</systemPath>
</dependency>
```

## Usage

### Set up New Relic Log4j2 Appender

Follow the instructions for setting up the New Relic Log4j2 Appender.

### Log4J2 XML Configuration

Replace `[your-api-key]` with the ingest key obtained from the New Relic platform.

#### log4j2.xml:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Configuration status="INFO" name="cloudhub" packages="com.newrelic.labs">
    <Appenders>
        <NewRelicBatchingAppender name="NewRelicAppender"
                                  apiKey="YOUR_API_KEY"
                                  apiUrl="https://log-api.newrelic.com/log/v1"
                                  logType="muleLog"
                                  applicationName="your-application-name"
                                  batchSize="2000"
                                  maxMessageSize="1048576"
                                  flushInterval="120000"
                                  customFields="businessGroup=exampleGroup,environment=production"
                                  mergeCustomFields="true"
                                  maxRetries="3"
                                  connPoolSize="10"
                                  queueCapacity="2097152"
                                  obfuscationPatterns="\d{4}-\d{4}-\d{4}-\d{4}^^\d{2}/\d{2}"
                                  timeout="15000"
                                  unwrapJson="false">
            <PatternLayout pattern="[%d{MM-dd HH:mm:ss}] %-5p %c{1} [%t]: %m%n"/>
        </NewRelicBatchingAppender>
    </Appenders>
    <Loggers>
        <AsyncRoot level="INFO">
            <!-- Comment out the NewRelicAppender reference to disable it -->
            <AppenderRef ref="NewRelicAppender"/>
        </AsyncRoot>
    </Loggers>
</Configuration>
```


### Parameters


| Parameter           | Required? | Default Value          | Description                                                                 |
|---------------------|-----------|------------------------|-----------------------------------------------------------------------------|
| name                | Yes       |                        | Name used to register Log4j Appender                                        |
| apiKey              | Yes       |                        | API key for authenticating with New Relic's logging service                 |
| apiUrl              | Yes       |                        | URL for New Relic's log ingestion API                                       |
| logType             | No        | "muleLog"              | Type of log being sent                                                      |
| applicationName     | Yes       |                        | Name of the application generating the logs                                 |
| batchSize           | No        | 2000                   | Maximum number of log entries to batch together before sending to New Relic |
| maxMessageSize      | No        | 1048576                | Maximum size (in bytes) of the payload to be sent in a single HTTP request  |
| flushInterval       | No        | 120000                 | Interval (in milliseconds) at which the log entries are flushed to New Relic|
| customFields        | No        |                        | Add extra context to your logs with custom fields, represented as comma-separated name-value pairs.|
| mergeCustomFields   | No        | "false"                | Whether to merge custom fields into the main log attributes                 |
| maxRetries          | No        | 3                      | Maximum number of retry attempts for sending logs                           |
| connPoolSize        | No        | 5                      | Size of the connection pool for HTTP requests                               |
| queueCapacity       | No        | 2097152                | Maximum capacity (in bytes) of the log queue                                |
| timeout             | No        | 30000                  | Connection timeout (in milliseconds) for HTTP requests                      |
| obfuscationPatterns | No        |                        | Double caret (^^) separated RegEx patterns to obfuscate the matched pattern in the message. Refer to the example above for obfuscating credit card numbers and expiry dates                  |
| unwrapJson          | No        | false                  | Controls JSON message processing behavior. When `false` (default), maintains original `message.x.y` structure. When `true`, unwraps JSON to flat attributes like `x.y` |
| preservePayloadJson | No        | false                  | When `true`, keeps a top-level `payload` key intact as a single attribute instead of being decomposed into `payload.<field>` sub-attributes by New Relic. Shorthand for `preserveJsonKeys="payload"`. See [Preserving payload JSON](#preserving-payload-json-v1113) below. |
| preserveJsonKeys    | No        |                        | Comma-separated list of top-level JSON key names (case-insensitive) to keep intact, in addition to `payload` if `preservePayloadJson="true"` is also set. E.g. `preserveJsonKeys="requestBody,responseData"`. See [Preserving payload JSON](#preserving-payload-json-v1113) below. |

---

## JSON Message Processing [v1.1.10+]

The appender supports configurable JSON message processing to optimize how JSON log data appears in New Relic.

### unwrapJson Parameter

The `unwrapJson` parameter controls how JSON messages are processed:

- **`unwrapJson="false"` (default)**: Maintains original behavior where JSON content appears as nested attributes under `message.*`
- **`unwrapJson="true"`: Unwraps JSON content to create flat, top-level attributes**

### Example Behavior

Given a JSON log message:
```json
{"status": "success", "user": {"id": 123, "name": "John"}}
```

**With `unwrapJson="false"` (default)**:
- New Relic attributes: `message.status`, `message.user.id`, `message.user.name`
- **Use for**: Existing deployments, backward compatibility

**With `unwrapJson="true"`**:
- New Relic attributes: `status`, `user.id`, `user.name`  
- **Use for**: Cleaner attribute structure, easier querying

### Layout Compatibility

JSON processing works with both Log4j2 layouts:

#### JsonLayout
```xml
<NewRelicBatchingAppender name="NewRelicAppender" 
                          apiKey="YOUR_API_KEY"
                          unwrapJson="true">
    <JsonLayout compact="true" eventEol="true"/>
</NewRelicBatchingAppender>
```

#### PatternLayout
```xml
<NewRelicBatchingAppender name="NewRelicAppender"
                          apiKey="YOUR_API_KEY" 
                          unwrapJson="true">
    <PatternLayout pattern="[%d{MM-dd HH:mm:ss}] %-5p %c{1} [%t]: %m%n"/>
</NewRelicBatchingAppender>
```

### Migration Guide

**For new deployments**: Consider using `unwrapJson="true"` for cleaner attribute structure.

**For existing deployments**: Keep `unwrapJson="false"` (default) to maintain existing dashboards and alerts that rely on `message.*` attributes.

## Preserving Payload JSON [v1.1.14+]

### The problem

New Relic's Log API automatically parses any attribute value that is valid JSON text and flattens its fields into dot-notation sub-attributes (e.g. a nested `payload` object becomes `payload.messageId`, `payload.statusCode`, etc.). This happens at ingestion regardless of layout choice, and independently of any [Parsing Rule](#create-grok-parsing-rule-at-new-relic-platform) you may have configured — a Parsing Rule adds extracted attributes on top, it does not suppress New Relic's native JSON flattening.

If your log message is a JSON object with a nested `payload` field that you want to keep intact — e.g. because it's a request/response body you want to query or copy as a single JSON document — this default flattening will break it apart.

### The `preservePayloadJson` Parameter

When `preservePayloadJson="true"` and `unwrapJson="true"`, the appender checks whether the (already-unwrapped) log message is a JSON object with a top-level key named `payload`. If found, that key's value is re-serialized and prefixed with a `##` marker before the whole message is sent — e.g.:

```json
"payload": "##{\"messageId\":\"...\",\"statusCode\":\"Success\",\"rooms\":[...]}"
```

The `##` prefix means the value no longer parses as valid JSON on its own, so New Relic leaves it as a single opaque string attribute instead of decomposing it. Every other field in the message (`sourceApp`, `correlationId`, etc.) is untouched and continues to flatten normally.

```xml
<NewRelicBatchingAppender name="NewRelicAppender"
                          apiKey="YOUR_API_KEY"
                          apiUrl="https://log-api.newrelic.com/log/v1"
                          unwrapJson="true"
                          preservePayloadJson="true">
    <JsonLayout compact="true" eventEol="true"/>
</NewRelicBatchingAppender>
```

**Recovering the original JSON:** consumers reading the `payload` attribute (NRQL, dashboards, scripts) need to strip the leading `##` before parsing it as JSON, e.g. `substring(payload, 2)`.

**Requires `unwrapJson="true"`**: this feature inspects the message after it has already been unwrapped from the raw layout output; it has no effect if `unwrapJson` is `false` or the message has no top-level `payload` key.

**Default is `false`**: existing deployments see no change in behavior unless this is explicitly enabled.

### The `preserveJsonKeys` Parameter

Not every Mule flow calls its request/response field `payload`, and some need more than one field protected. `preserveJsonKeys` generalizes the same mechanism to any set of top-level key names:

```xml
<NewRelicBatchingAppender name="NewRelicAppender"
                          apiKey="YOUR_API_KEY"
                          apiUrl="https://log-api.newrelic.com/log/v1"
                          unwrapJson="true"
                          preserveJsonKeys="requestBody,responseData">
    <JsonLayout compact="true" eventEol="true"/>
</NewRelicBatchingAppender>
```

- **Case-insensitive**: `preserveJsonKeys="requestbody"` matches a JSON field named `requestBody`, `RequestBody`, etc.
- **Comma-separated**: list as many key names as needed; each is matched and protected independently.
- **Combines with `preservePayloadJson`**: if both are set, the keys are unioned rather than one overriding the other — e.g. `preservePayloadJson="true" preserveJsonKeys="requestBody"` protects both `payload` and `requestBody`.
- **Same mechanism as above**: each protected key's value gets the `##` marker treatment; strip it the same way before parsing the value back to JSON.

### Configuration Examples

#### Default Configuration (Backward Compatible)
```xml
<NewRelicBatchingAppender name="NewRelicAppender"
                          apiKey="YOUR_API_KEY"
                          apiUrl="https://log-api.newrelic.com/log/v1">
    <!-- unwrapJson defaults to false - maintains message.* structure -->
    <PatternLayout pattern="[%d{MM-dd HH:mm:ss}] %-5p %c{1} [%t]: %m%n"/>
</NewRelicBatchingAppender>
```

#### Enhanced JSON Processing
```xml
<NewRelicBatchingAppender name="NewRelicAppender"
                          apiKey="YOUR_API_KEY"
                          apiUrl="https://log-api.newrelic.com/log/v1"
                          unwrapJson="true">
    <!-- Creates flat attributes for easier querying -->
    <JsonLayout compact="true" eventEol="true"/>
</NewRelicBatchingAppender>
```

---

## Log4j2 Layouts

### PatternLayout

- **Purpose**: Formats logs in a customizable text format.
- **Example**:
  ```xml
  <PatternLayout pattern="[%d{MM-dd HH:mm:ss}] %-5p %c{1} [%t]: %m%n"/>
  ```
- **Use Case**: Ideal for human-readable logs.

### JsonLayout

- **Purpose**: Formats logs as JSON objects for structured logging.
- **Example**:
  ```xml
  <JsonLayout compact="true" eventEol="true"/>
  ```
- **Use Case**: Suitable for integration with log management systems.

### Choosing Layout

- **PatternLayout**: For text-based logs.
- **JsonLayout**: For structured, machine-readable logs.

--- 

## Custom Fields [ v1.0.1 + ]
Custom fields provide a way to include additional custom data in your logs. They are represented as comma-separated name-value pairs. This feature allows you to add more context to your logs, making them more meaningful and easier to analyze.

## Configuring Custom Fields as Subfields of Custom Fields [v1.0.3+]
Starting from version 1.0.3, a new configuration parameter `mergeCustomFields` has been added. By default, all custom fields will be available as subfields under the `custom` field (e.g., `custom.field1`, `custom.field2`). If `mergeCustomFields` is set to `true`, custom fields will be available as main attributes (e.g., `field1`, `field2`).

## Linking Logs to an APM Service (`service.name`)
The appender does not send `service.name` by default. Without it, logs reach New Relic Logs but are not linked to your APM service. If you set `service.name` through `customFields`, the logs also appear under the **Logs** tab of that service in New Relic.

1. Make the exact APM service name available as a property. The name is case-sensitive and must match your APM entity. For example, in Mule Runtime Manager, go to **Settings > Properties** and add `newrelic.applicationName`.
2. Set `service.name` in `customFields` in `log4j2.xml`, and set `mergeCustomFields="true"`:

```xml
<NewRelicBatchingAppender name="NewRelicAppender"
                          apiKey="YOUR_API_KEY"
                          apiUrl="https://log-api.newrelic.com/log/v1"
                          customFields="service.name=${sys:newrelic.applicationName}"
                          mergeCustomFields="true">
    <PatternLayout pattern="[%d{MM-dd HH:mm:ss}] %-5p %c{1} [%t]: %m%n"/>
</NewRelicBatchingAppender>
```

- You can use your own property name in place of `newrelic.applicationName`.
- `mergeCustomFields="true"` is required. Without it, the field is nested as `custom.service.name`, and New Relic does not use it to link the logs.
- To add other custom fields, separate them with commas, for example `customFields="service.name=${sys:newrelic.applicationName},environment=production"`.

## Configuring queueCapacity and connPoolSize [v1.0.6+]
Starting from version 1.0.6, the queueCapacity and connPoolSize parameters are exposed to allow for fine-tuning of the appender's performance, especially under high load conditions. These parameters help manage the flow of log data and the efficiency of network connections.

## JSON Message Processing [v1.1.10+]
Version 1.1.10 introduces configurable JSON message processing with the `unwrapJson` parameter. This feature provides control over how JSON log messages are structured in New Relic, offering both backward compatibility and enhanced attribute organization.

### TLS 1.2 Requirement

New Relic only accepts connections from clients using TLS version 1.2 or greater. Ensure that your execution environment is configured to use TLS 1.2 or greater.

### Create GROK Parsing Rule at New Relic Platform

- **Name**: `NRMuleParser`
- **Field to parse**: `message`
- **Filter logs based on NRQL**: `logtype = 'muleLog'`
- **Parsing rule**:
  ```sh
  %{LOGLEVEL:log.level}  %{DATA:log.logger} \[%{DATA:log.thread}\]: %{GREEDYDATA:log.message}
  ```

### Troubleshooting JSON Processing

**Issue**: JSON attributes not appearing as expected

**Solutions**:
1. **Verify JSON format**: Ensure log messages contain valid JSON
2. **Check unwrapJson setting**: 
   - `unwrapJson="false"`: Attributes appear as `message.fieldName`
   - `unwrapJson="true"`: Attributes appear as `fieldName`
3. **Layout compatibility**: Both JsonLayout and PatternLayout support JSON processing
4. **NRQL queries**: Adjust queries based on your unwrapJson setting:
   ```sql
   -- For unwrapJson="false" (default)
   SELECT * FROM Log WHERE message.status = 'error'
   
   -- For unwrapJson="true"  
   SELECT * FROM Log WHERE status = 'error'
   ```

## Sample log details at New Relic Platform

<img width="715" alt="image" src="https://github.com/user-attachments/assets/1827277a-a640-44d7-ba5a-bab6b3c0c96a">


## Building

Please ensure JDK 8 is installed for this build.

### Building the Local JAR File

```sh
cd custom-log4j2-appender
./build-local.sh 
```

### Copying the Local JAR File to the Destination

Example:

```sh
cp build/libs/custom-log4j2-appender.jar /Users/gsidhwani/AnypointStudio/studio-workspace/samplemuleapp/src/main/resources/
```

## Scripts

### `publish-jar.sh` and `publish-shadowJar.sh`

These scripts generate a Maven publishing compatible bundle for publishing to Maven Central. This is for New Relic's use, and users are not required to use it. They should mention this dependency in their application's `pom.xml` file to pull it directly from Maven Central or build locally as per the instructions above.

## Support

New Relic has open-sourced this project. This project is provided AS-IS WITHOUT WARRANTY OR DEDICATED SUPPORT. Issues and contributions should be reported to the project here on GitHub.

### Community Support

We encourage you to bring your experiences and questions to the [Explorers Hub](https://discuss.newrelic.com) where our community members collaborate on solutions and new ideas.

## Contributing

We encourage your contributions to improve the New Relic Log4j 2 Appender! When you submit your pull request, you'll need to sign the CLA via the click-through using CLA-Assistant. You only have to sign the CLA one time per project. If you have any questions, or to execute our corporate CLA (required if your contribution is on behalf of a company), please drop us an email at opensource@newrelic.com.

### A Note About Vulnerabilities

As noted in our [security policy](../../security/policy), New Relic is committed to the privacy and security of our customers and their data. We believe that coordinated disclosure by security researchers and engaging with the security community are important means to achieve our security goals.

If you believe you have found a security vulnerability in this project or any of New Relic's products or websites, we welcome and greatly appreciate you reporting it to New Relic through [HackerOne](https://hackerone.com/newrelic).

## License

The New Relic Log4j 2 Appender is licensed under the [Apache 2.0](http://apache.org/licenses/LICENSE-2.0.txt) License.

