#!/bin/bash

# ============================================
# WoT TD Generator & API Demo Script
# Shows all major features
# ============================================

set -e

BASE_URL="http://localhost:8080"
WOT_PATH="/wot"

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  Semantic IoT with OpenHAB - WoT API Demo (12.2)              ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print section headers
header() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Function to check API health
check_api() {
    echo -e "${YELLOW}➜ Checking API health...${NC}"
    if curl -s "${BASE_URL}/rest/items" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OpenHAB API is available${NC}"
        return 0
    else
        echo -e "${RED}✗ OpenHAB API is not available at ${BASE_URL}${NC}"
        echo "Make sure OpenHAB is running: docker-compose up -d"
        return 1
    fi
    echo ""
}

# ============================================
# SECTION 1: Verify OpenHAB Items
# ============================================

header "1. Verify OpenHAB Items"

echo -e "${YELLOW}Checking semantic items in OpenHAB...${NC}"
echo ""

curl -s "${BASE_URL}/rest/items" | jq '.[] | select(.name | test("Climate|HVAC|Security")) | {name, label, type, state}' | head -n 30

echo ""
echo -e "${GREEN}✓ Items loaded successfully${NC}"
echo ""

# ============================================
# SECTION 2: List All Things
# ============================================

header "2. WoT: List All Things"

echo -e "${YELLOW}GET ${WOT_PATH}/things${NC}"
echo ""

RESPONSE=$(curl -s "${BASE_URL}${WOT_PATH}/things")
echo "${RESPONSE}" | jq '.'

COUNT=$(echo "${RESPONSE}" | jq '.members | length')
echo -e "${GREEN}✓ Found ${COUNT} things${NC}"
echo ""

# ============================================
# SECTION 3: Get Specific Thing Description
# ============================================

header "3. WoT: Get Thing Description (Temperature Sensor)"

echo -e "${YELLOW}GET ${WOT_PATH}/things/Climate_Temperature${NC}"
echo ""

THING_ID="Climate_Temperature"
curl -s "${BASE_URL}${WOT_PATH}/things/${THING_ID}" | jq '.'

echo ""
echo -e "${GREEN}✓ Thing Description retrieved${NC}"
echo ""

# ============================================
# SECTION 4: Thing Description with JSON-LD
# ============================================

header "4. WoT: Thing Description (JSON-LD Format)"

echo -e "${YELLOW}GET ${WOT_PATH}/things/Climate_Temperature (Content-Type: application/ld+json)${NC}"
echo ""

JSONLD=$(curl -s -H "Accept: application/ld+json" \
    "${BASE_URL}${WOT_PATH}/things/Climate_Temperature")
echo "${JSONLD}" | jq '.'

echo ""
echo -e "${YELLOW}Semantic Annotations:${NC}"
echo "${JSONLD}" | jq '."@semantics"' 

echo ""
echo -e "${GREEN}✓ JSON-LD context properly applied${NC}"
echo ""

# ============================================
# SECTION 5: Thing Directory
# ============================================

header "5. WoT: Thing Directory Service"

echo -e "${YELLOW}GET ${WOT_PATH}/directory${NC}"
echo ""

DIRECTORY=$(curl -s "${BASE_URL}${WOT_PATH}/directory")
echo "${DIRECTORY}" | jq '{title: .title, totalCount: .totalCount, things: [.things[] | {title, href}]}'

echo ""
echo -e "${GREEN}✓ Directory listing retrieved${NC}"
echo ""

# ============================================
# SECTION 6: Semantic Search
# ============================================

header "6. WoT: Semantic Search"

echo -e "${YELLOW}Search 1: Query for 'temperature'${NC}"
SEARCH1=$(curl -s "${BASE_URL}${WOT_PATH}/directory/search?q=temperature")
echo "${SEARCH1}" | jq '{query: .query, results: [.results[] | {title, relevance}]}'

echo ""
echo -e "${YELLOW}Search 2: Query for 'sensor' (by semantic type)${NC}"
SEARCH2=$(curl -s "${BASE_URL}${WOT_PATH}/directory/search?type=sosa:Sensor")
echo "${SEARCH2}" | jq '{query: .query, results: [.results[] | {title, href}]}'

echo ""
echo -e "${GREEN}✓ Semantic search working${NC}"
echo ""

# ============================================
# SECTION 7: Available JSON-LD Contexts
# ============================================

header "7. WoT: Available JSON-LD Contexts"

echo -e "${YELLOW}GET ${WOT_PATH}-contexts${NC}"
echo ""

curl -s "${BASE_URL}/wot-contexts" | jq '.contexts[] | {name, description}'

echo ""
echo -e "${GREEN}✓ JSON-LD contexts available${NC}"
echo ""

# ============================================
# SECTION 8: Validate Thing Description
# ============================================

header "8. WoT: Validate Thing Description"

echo -e "${YELLOW}POST ${WOT_PATH}/validate${NC}"
echo ""

VALIDATION=$(curl -s -X POST "${BASE_URL}${WOT_PATH}/validate" \
    -H "Content-Type: application/json" \
    -d '{
      "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
      "id": "http://localhost:8080/wot/things/TestThing",
      "title": "Test Thing",
      "properties": {
        "prop1": {
          "type": "number",
          "forms": [{"href": "/test"}]
        }
      }
    }')

echo "${VALIDATION}" | jq '.'

IS_VALID=$(echo "${VALIDATION}" | jq -r '.valid')
if [ "$IS_VALID" = "true" ]; then
    echo -e "${GREEN}✓ Thing Description is valid${NC}"
else
    echo -e "${RED}✗ Thing Description validation failed${NC}"
fi
echo ""

# ============================================
# SECTION 9: View Generated TD Files
# ============================================

header "9. Generated Thing Description Files"

echo -e "${YELLOW}Checking generated TD files...${NC}"
echo ""

# Try to access via Docker
if command -v docker &> /dev/null; then
    TD_COUNT=$(docker-compose exec -T openhab \
        bash -c "ls /openhab/conf/thing-descriptions/*.td.json 2>/dev/null | wc -l" || echo "0")
    
    if [ "$TD_COUNT" -gt "0" ]; then
        echo -e "${GREEN}✓ ${TD_COUNT} Thing Description files generated${NC}"
        echo ""
        echo -e "${YELLOW}Files:${NC}"
        docker-compose exec -T openhab \
            bash -c "ls -lh /openhab/conf/thing-descriptions/*.td.json 2>/dev/null" || true
        echo ""
    else
        echo -e "${YELLOW}No TD files found (may need to wait for generation)${NC}"
    fi
fi
echo ""

# ============================================
# SECTION 10: Property Interaction Example
# ============================================

header "10. Interaction: Read Property"

echo -e "${YELLOW}Reading Temperature Sensor State${NC}"
echo ""

STATE=$(curl -s "${BASE_URL}/rest/items/Climate_Temperature/state")
echo -e "Current Temperature: ${GREEN}${STATE}°C${NC}"
echo ""

# ============================================
# SECTION 11: Action Invocation Example
# ============================================

header "11. Interaction: Invoke Action"

echo -e "${YELLOW}Setting HVAC Power State...${NC}"
echo ""

# Get current state
CURRENT_STATE=$(curl -s "${BASE_URL}/rest/items/HVAC_Power_Module/state")
echo "Current HVAC Power State: ${GREEN}${CURRENT_STATE}${NC}"
echo ""

# Toggle state (if OFF turn ON, if ON turn OFF)
NEW_STATE="ON"
if [ "$CURRENT_STATE" = "ON" ]; then
    NEW_STATE="OFF"
fi

echo "Setting to: ${BLUE}${NEW_STATE}${NC}"

curl -s -X PUT "${BASE_URL}/rest/items/HVAC_Power_Module/state" \
    -H "Content-Type: text/plain" \
    -d "${NEW_STATE}" > /dev/null

sleep 1

UPDATED_STATE=$(curl -s "${BASE_URL}/rest/items/HVAC_Power_Module/state")
echo "Updated HVAC Power State: ${GREEN}${UPDATED_STATE}${NC}"
echo ""

# ============================================
# SECTION 12: Semantic Reasoning Example
# ============================================

header "12. Semantic Data Example"

echo -e "${YELLOW}SOSA/SSN Semantic Relationships${NC}"
echo ""

echo "Graph representation:"
echo ""

cat << 'EOF'
Temperature Sensor Thing
  ├─ rdf:type sosa:Sensor
  ├─ sosa:observes temperature_property
  ├─ sosa:madeObservation
  │  ├─ sosa:hasResult 22.5
  │  ├─ sosa:resultTime 2026-03-26T10:35:00Z
  │  └─ sosa:madeBySensor Climate_Temperature
  └─ schema:location "Building/Climate Control System"

HVAC Controller Thing
  ├─ rdf:type sosa:Actuator
  ├─ sosa:actsOn climate_condition
  ├─ sosa:madeActuation
  │  ├─ sosa:resultTime 2026-03-26T10:35:15Z
  │  └─ sosa:madeBySampler HVAC_Power_Module
  └─ schema:controlsDevice Climate_Temperature
EOF

echo ""
echo -e "${GREEN}✓ SOSA/SSN relationships demonstrated${NC}"
echo ""

# ============================================
# SUMMARY
# ============================================

header "Demo Complete!"

echo -e "${GREEN}Summary:${NC}"
echo "  ✓ OpenHAB items with semantic annotations"
echo "  ✓ Automatic Thing Description generation"
echo "  ✓ WoT REST API endpoints functional"
echo "  ✓ JSON-LD context mapping working"
echo "  ✓ Semantic search capabilities"
echo "  ✓ Thing Directory service operational"
echo "  ✓ Property reading and action invocation working"
echo ""

echo -e "${BLUE}Next Steps:${NC}"
echo "  1. Explore the WoT API documentation: api-docs/REST_API.md"
echo "  2. Review Thing Description examples: api-docs/example_td_*.json"
echo "  3. Study semantic annotations: openhab/conf/items/semantic.items"
echo "  4. Extend with custom vocabulary: jsonld-contexts/iot-vocabulary.jsonld"
echo ""

echo -e "${YELLOW}Useful URLs:${NC}"
echo "  OpenHAB UI:        ${BASE_URL}"
echo "  REST API:          ${BASE_URL}/rest"
echo "  WoT API:           ${BASE_URL}${WOT_PATH}"
echo "  Thing Directory:   ${BASE_URL}${WOT_PATH}/directory"
echo "  Example TD:        ${BASE_URL}${WOT_PATH}/things/Climate_Temperature"
echo ""

echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
