# Quick Start Guide - Semantic IoT (12.2)

## 30-Second Setup

```bash
cd ~/Desktop/IOT/12.2
docker-compose up -d
sleep 30
curl http://localhost:8080/wot/things | jq .
```

## What You Get

- ✅ **OpenHAB 4.x** with semantic items
- ✅ **MQTT Broker** (Mosquitto) 
- ✅ **WoT REST API** at `/wot/*`
- ✅ **7 semantic items** with W3C annotations
- ✅ **Thing Directory** for discovery
- ✅ **JSON-LD contexts** for semantic web

## Key URLs

| Feature | URL | Description |
|---------|-----|-------------|
| OpenHAB UI | http://localhost:8080 | Web interface |
| WoT Things | http://localhost:8080/wot/things | List all semantic items |
| Thing Example | http://localhost:8080/wot/things/Climate_Temperature | Get Temperature TD |
| Directory | http://localhost:8080/wot/directory | Search & discovery |
| API Docs | http://localhost:8080 → REST Docs | Full API reference |

## Common Commands

```bash
# List all things
curl http://localhost:8080/wot/things | jq .

# Get Thing with semantic annotations
curl -H "Accept: application/ld+json" \
  http://localhost:8080/wot/things/Climate_Temperature | jq .

# Search for sensors
curl "http://localhost:8080/wot/directory/search?q=temperature" | jq .

# Validate Thing Description
curl -X POST http://localhost:8080/wot/validate \
  -H "Content-Type: application/json" \
  -d @api-docs/example_td_temperature.json | jq .

# Check SOSA annotations
curl http://localhost:8080/wot/things/HVAC_Power_Module | \
  jq '."@semantics"'
```

## Run Demo

```bash
# Requires bash/shell
chmod +x demo.sh
./demo.sh
```

## File Locations

```
12.2/
├── README.md              ← START HERE (architecture overview)
├── INSTALLATION_GUIDE.md  ← Detailed setup steps
├── STANDARDS.md           ← W3C/SOSA compliance details
├── PROJECT_STATUS.md      ← What's implemented
│
├── openhab/
│   └── conf/
│       ├── items/semantic.items       ← Semantic items
│       └── rules/wot_*.rules          ← Automation rules
│
└── api-docs/
    ├── REST_API.md                    ← API documentation
    ├── example_td_*.json              ← Example Thing Descriptions
    └── openapi.yaml                   ← Swagger/OpenAPI spec
```

## Troubleshooting

**OpenHAB not starting?**
```bash
docker-compose down -v
docker-compose up -d openhab
docker-compose logs openhab -f
```

**Can't access REST API?**
```bash
# Check if containers are running
docker-compose ps

# Check HTTP binding
curl http://localhost:8080/rest/extensions | grep http
```

**TD not generating?**
```bash
# Check logs
docker-compose logs openhab | grep "WoT-TD"

# Manually trigger
curl -X PUT http://localhost:8080/rest/items/Climate_Temperature/state \
  -H "Content-Type: text/plain" -d "22.5"
```

## Next Steps

1. **Study the implementation:**
   - Read `README.md` for architecture
   - Review semantic.items for annotations
   - Check example TDs in api-docs/

2. **Explore the API:**
   - Browse http://localhost:8080/wot/things
   - Try semantic search
   - Validate example TDs

3. **Extend the system:**
   - Add new semantic items
   - Create custom JSON-LD contexts
   - Implement domain-specific logic

4. **Learn the standards:**
   - Read STANDARDS.md
   - Study W3C WoT specification
   - Understand SOSA/SSN ontology

## Architecture at a Glance

```
OpenHAB Items
    ↓
[Semantic Metadata]
    ↓
WoT TD Generator
    ↓
Thing Descriptions (JSON-LD)
    ↓
REST API + Directory Service
    ↓
External Systems (WoT apps, semantic tools)
```

## Support

- **Documentation:** See README.md, STANDARDS.md
- **API Reference:** api-docs/REST_API.md
- **Examples:** api-docs/example_td_*.json
- **Standards:** W3C, SOSA/SSN specs linked in STANDARDS.md

---

**Ready to explore?** Start with `README.md` or visit http://localhost:8080
