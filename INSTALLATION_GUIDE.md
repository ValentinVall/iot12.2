# Installation Guide - Semantic IoT with OpenHAB (12.2)

## Prerequisites

### System Requirements
- **OS:** Windows, Linux, or macOS
- **Docker & Docker Compose:** 20.10+
- **RAM:** Minimum 2GB (4GB recommended)
- **Disk Space:** 5GB free
- **Network:** Local network access for OpenHAB (8080), Mosquitto (1883)

### Software Dependencies
- OpenHAB 4.1+
- Eclipse Mosquitto MQTT Broker
- Python 3.8+ (for testing scripts)
- curl or Postman (for API testing)
- Visual Studio Code or text editor

---

## Step 1: Project Setup

### 1a. Clone/Copy Project Structure

```bash
# Navigate to IoT workspace
cd ~/Desktop/IOT

# Create 12.2 directory (or verify existing)
mkdir -p 12.2
cd 12.2

# Copy provided files to working directory
# (If using git, clone the repository)
```

### 1b. Verify Directory Structure

```bash
tree -L 2 12.2/
# Output should show:
# 12.2/
# ├── openhab/
# │   └── conf/
# ├── td-generator/
# ├── jsonld-contexts/
# ├── td-directory/
# ├── api-docs/
# ├── docker-compose.yml
# └── README.md
```

---

## Step 2: Docker Environment Setup

### 2a. Configure Mosquitto

Create/update mosquitto configuration:

```bash
mkdir -p 12.2/mosquitto/config
mkdir -p 12.2/mosquitto/data
mkdir -p 12.2/mosquitto/log
```

Create `12.2/mosquitto/config/mosquitto.conf`:

```conf
# General Configuration
listener 1883
protocol mqtt

listener 9001
protocol websockets

# Allow anonymous access
allow_anonymous true

# Logging
log_dest file /mosquitto/log/mosquitto.log
log_dest stdout
log_type all
log_timestamp true

# Persistence
persistence true
persistence_location /mosquitto/data/

# Max queued messages
max_queued_messages 1000
```

### 2b. Create OpenHAB Directories

```bash
mkdir -p 12.2/openhab/conf/{items,rules,metadata,transform}
mkdir -p 12.2/openhab/userdata/{cache,config,etc,jsondb,logs,secrets,tmp}
```

### 2c. Create Thing Descriptions Directory

```bash
mkdir -p 12.2/openhab/conf/thing-descriptions
```

---

## Step 3: Copy Configuration Files

### 3a. Copy Items Configuration

Copy the semantic items file:

```bash
cp -v 12.2/openhab/conf/items/semantic.items \
       12.2/openhab/conf/items/
```

### 3b. Copy Rules

Copy WoT TD generation rules:

```bash
cp -v 12.2/openhab/conf/rules/wot_td_generation.rules \
       12.2/openhab/conf/rules/
cp -v 12.2/openhab/conf/rules/wot_rest_api.rules \
       12.2/openhab/conf/rules/
```

### 3c. Copy JSON-LD Contexts

Copy context definitions (to be served by OpenHAB):

```bash
cp -v 12.2/jsonld-contexts/*.jsonld \
       12.2/openhab/conf/transform/
```

---

## Step 4: OpenHAB Installation & Configuration

### 4a. Install Required Addons

OpenHAB must have these bindings/addons installed:

1. **HTTP Binding** (for REST API)
   - Used for Thing Description serving
   - Allows custom HTTP endpoints

2. **Transform Add-on**
   - XPATH, JSON, JavaScript transforms
   - Used for TD generation and validation

3. **MQTT Binding**
   - Already required from 12.1
   - For device connectivity

4. **Persistence Add-on** (RRD4J)
   - For historical data storage

**Installation via OpenHAB Console:**

```bash
# SSH into OpenHAB container or use console
# Add-ons → Bindings → Install:
# - HTTP Binding
# - MQTT Binding
# Add-ons → Persistence → Install:
# - RRD4J Persistence
# Add-ons → Transformations → Install:
# - JavaScript, JSON, String Transformations
```

### 4b. Configure HTTP Binding

Edit or create `12.2/openhab/conf/services/http.cfg`:

```properties
# HTTP Binding Configuration
org.openhab.binding.http:timeout=5000
org.openhab.binding.http:bufferSize=2048
```

### 4c. Configure MQTT Binding

Edit `12.2/openhab/conf/services/mqtt.cfg`:

```properties
# MQTT Broker Connection
mqtt:broker.name=mosquitto
mqtt:broker.host=mosquitto
mqtt:broker.port=1883
mqtt:broker.secure=false
mqtt:broker.clientId=openhab
mqtt:broker.qos=1
mqtt:broker.username=
mqtt:broker.password=
```

---

## Step 5: Docker Deployment

### 5a. Build and Start Containers

```bash
cd ~/Desktop/IOT/12.2

# Pull latest images
docker-compose pull

# Start services (detached mode)
docker-compose up -d

# Verify containers started
docker-compose ps
# Output:
# NAME                STATUS              PORTS
# iot_mosquitto       Up 30s (healthy)    0.0.0.0:1883->1883/tcp
# iot_openhab         Up 45s (healthy)    0.0.0.0:8080->8080/tcp
```

### 5b. Wait for OpenHAB Startup

OpenHAB takes some time to fully initialize:

```bash
# Monitor startup logs
docker-compose logs -f openhab

# Wait for "Started OpenHAB" message (~2-3 minutes)
# Then press Ctrl+C to exit log view
```

---

## Step 6: Verify Installation

### 6a. OpenHAB Web UI

Access OpenHAB web interface:

```
http://localhost:8080
```

- Create admin user on first visit
- Navigate to Settings → Items to see loaded items
- Check Settings → Bindings for installed add-ons

### 6b. REST API Test

Test OpenHAB REST API:

```bash
# Get items list
curl http://localhost:8080/rest/items

# Output should include Climate_Temperature, etc.
```

### 6c. MQTT Connection Test

Test Mosquitto broker:

```bash
# Inside mosquitto container
docker-compose exec mosquitto mosquitto_pub \
  -h localhost -t "test/topic" -m "Hello IoT"

# In another terminal
docker-compose exec mosquitto mosquitto_sub \
  -h localhost -t "test/topic"
# Should receive: "Hello IoT"
```

### 6d. Check TD Generation

Wait 1-2 minutes after OpenHAB startup, then:

```bash
# Check if TDs were generated
docker-compose exec openhab ls \
  /openhab/conf/thing-descriptions/

# Should list: Climate_Temperature.td.json, etc.

# View a generated TD
docker-compose exec openhab cat \
  /openhab/conf/thing-descriptions/Climate_Temperature.td.json | jq .
```

---

## Step 7: Configure Semantic Metadata

### 7a. Add Semantic Tags to Items

Via OpenHAB UI:

1. Settings → Items
2. Click on `Climate_Temperature`
3. In "Metadata" section, add:
   - **Key:** `semanticProperty`
   - **Value:**
     ```
     type=sosa:ObservableProperty
     observedBy=TemperatureSensor1
     phenomenon=temperature
     unitOfMeasure=Celsius
     ```
4. Save

### 7b. Verify Metadata

```bash
# Check item metadata via API
curl http://localhost:8080/rest/items/Climate_Temperature

# Should include "metadata" section with semanticProperty
```

---

## Step 8: Test WoT REST API

### 8a. List All Things

```bash
curl http://localhost:8080/wot/things | jq .
```

**Expected Output:**
```json
{
  "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
  "type": "IndividualResourceCollection",
  "members": [
    {
      "@id": "http://localhost:8080/wot/things/Climate_Temperature",
      "title": "Temperature Sensor",
      "href": "http://localhost:8080/wot/things/Climate_Temperature"
    }
  ]
}
```

### 8b. Get Thing Description

```bash
# Get as JSON-LD
curl -H "Accept: application/ld+json" \
  http://localhost:8080/wot/things/Climate_Temperature | jq .

# Get as plain JSON
curl http://localhost:8080/wot/things/Climate_Temperature | jq .
```

### 8c. Get Directory

```bash
curl http://localhost:8080/wot/directory | jq .
```

### 8d. Search Things

```bash
# Search for temperature-related things
curl "http://localhost:8080/wot/directory/search?q=temperature" | jq .

# Search for sensors
curl "http://localhost:8080/wot/directory/search?type=sosa:Sensor" | jq .
```

### 8e. List JSON-LD Contexts

```bash
curl http://localhost:8080/wot-contexts | jq .
```

### 8f. Validate Thing Description

```bash
# Validate example TD
curl -X POST http://localhost:8080/wot/validate \
  -H "Content-Type: application/json" \
  -d @api-docs/example_td_temperature.json | jq .
```

---

## Step 9: Verify Semantic Integration

### 9a. Check SOSA Mappings

```bash
# Get Thing with semantic annotations
curl -H "Accept: application/ld+json" \
  http://localhost:8080/wot/things/Climate_Temperature | \
  jq '."@semantics"'

# Output should include:
# {
#   "type": "sosa:ObservableProperty",
#   "observedBy": "TemperatureSensor1",
#   "phenomenon": "temperature"
# }
```

### 9b. View Generated TD File

```bash
docker-compose exec openhab cat \
  /openhab/conf/thing-descriptions/Climate_Temperature.td.json | jq '.'
```

### 9c. Check Registry

```bash
docker-compose exec openhab cat \
  /openhab/conf/td-registry.json | jq '.things | length'
# Should output: number of registered things
```

---

## Step 10: Common Troubleshooting

### Issue: OpenHAB won't start

**Solution:**
```bash
# Check logs
docker-compose logs openhab | tail -50

# Common causes:
# - Insufficient disk space
# - Port 8080 already in use
# - Corrupted cache

# Clear cache and restart
docker-compose down -v
docker-compose up -d openhab
```

### Issue: MQTT connection fails

**Solution:**
```bash
# Check Mosquitto logs
docker-compose logs mosquitto

# Test MQTT connectivity
docker-compose exec openhab telnet mosquitto 1883

# Verify broker responds
docker-compose exec mosquitto mosquitto_pub \
  -h localhost -t "test" -m "test"
```

### Issue: REST API returns 404

**Solution:**
```bash
# Verify HTTP binding installed
curl http://localhost:8080/rest/extensions

# Check for http-binding in list

# Restart HTTP binding
# Settings → System → REST API → Restart
```

### Issue: Thing Descriptions not generated

**Solution:**
```bash
# Check if rules are loaded
docker-compose exec openhab grep -r "wot_td_generation" \
  /openhab/conf/rules/

# Check OpenHAB logs for rule errors
docker-compose logs openhab | grep "WoT-TD"

# Manually trigger generation by updating item
curl -X PUT http://localhost:8080/rest/items/Climate_Temperature/state \
  -H "Content-Type: text/plain" \
  -d "22.5"

# Check again
ls openhab/conf/thing-descriptions/
```

### Issue: Cannot access localhost:8080 from another machine

**Solution:**
```bash
# Get container IP
docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' iot_openhab

# Access using IP address
curl http://<container_ip>:8080

# Or configure in docker-compose.yml:
# ports:
#   - "0.0.0.0:8080:8080"
```

---

## Step 11: Performance Optimization

### Increase OpenHAB Memory

Edit `docker-compose.yml`:

```yaml
environment:
  EXTRA_JAVA_OPTS: "-Duser.timezone=Europe/Kyiv -Xmx2048m"
  JAVA_TOOL_OPTIONS: "-Xms1024m -Xmx2048m"
```

### Enable JSON Cache for TDs

Create `openhab/conf/transform/td-cache.cache`:

```properties
# Cache generated TDs
cache.td.enabled=true
cache.td.ttl=3600
```

---

## Step 12: Backup & Recovery

### Backup Configuration

```bash
# Create backup
docker-compose exec openhab tar -czf \
  /openhab/backup_$(date +%Y%m%d_%H%M%S).tar.gz \
  /openhab/conf /openhab/userdata

# Copy to host
docker cp iot_openhab:/openhab/backup_*.tar.gz ./
```

### Restore Configuration

```bash
# Extract backup into running container
docker cp backup_*.tar.gz iot_openhab:/openhab/
docker-compose exec openhab tar -xzf \
  /openhab/backup_*.tar.gz -C /openhab/
```

---

## Next Steps

1. ✅ **Verify all tests pass** - See Verification section in README.md
2. **Create additional semantic items** for your use case
3. **Extend vocabulary** - Add domain-specific concepts to `iot-vocabulary.jsonld`
4. **Implement reasoning** - Add SPARQL queries for semantic reasoning
5. **Deploy to production** - Set up proper security, persistence, backups

---

## Support & References

- [OpenHAB Documentation](https://www.openhab.org/docs/)
- [MQTT & Mosquitto Docs](https://mosquitto.org/documentation/)
- [W3C WoT Specification](https://www.w3.org/WoT/)
- [Docker Documentation](https://docs.docker.com/)

---

**Version:** 1.0.0  
**Last Updated:** March 26, 2026
