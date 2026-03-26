# Semantic IoT with OpenHAB (12.2)

## Overview

This project implements a **Web of Things (WoT)-compliant** Semantic IoT system using OpenHAB 4.x, demonstrating advanced semantic interoperability through automatic Thing Description generation, JSON-LD context management, and standards-based discovery mechanisms.

**Key Achievement:** Bridging OpenHAB IoT devices with W3C WoT standards while implementing SOSA/SSN ontologies for true semantic interoperability.

---

## Architecture

### System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                      OpenHAB 4.x Platform                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │           Semantic Item Layer (Items Registry)           │  │
│  │  ┌──────────────────────────────────────────────────┐   │  │
│  │  │ Climate_Temperature │ Climate_Humidity │ HVAC... │   │  │
│  │  │ [Semantic Metadata] │ [Semantic Tags] │ [SOSA]  │   │  │
│  │  └──────────────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                     │
│                            ▼                                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │   WoT Thing Description Generation Engine               │  │
│  │  ┌────────────────────────────────────────────────────┐ │  │
│  │  │  - TD Generator (JavaScript)                       │ │  │
│  │  │  - Automatic Properties/Actions/Events extraction  │ │  │
│  │  │  - Security definitions mapping                    │ │  │
│  │  │  - SOSA/SSN semantic annotation                    │ │  │
│  │  └────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                     │
│                            ▼                                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │   Rules Engine & Automation                            │  │
│  │  ┌────────────────────────────────────────────────────┐ │  │
│  │  │  - TD Lifecycle management                         │ │  │
│  │  │  - Registry synchronization                        │ │  │
│  │  │  - Event-driven updates                            │ │  │
│  │  │  - Semantic reasoning rules                        │ │  │
│  │  └────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                     │
│                            ▼                                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │          WoT TD Directory Service                       │  │
│  │  ┌────────────────────────────────────────────────────┐ │  │
│  │  │  - TD Registry (td-registry.json)                  │ │  │
│  │  │  - Semantic search indexing                        │ │  │
│  │  │  - Discovery API                                   │ │  │
│  │  │  - Directory validation                            │ │  │
│  │  └────────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                     │
│                            ▼                                     │
└────────────────────────────────────────────────────────────────┘
                             │
          ┌──────────────────┼──────────────────┐
          │                  │                  │
          ▼                  ▼                  ▼
    ┌──────────┐      ┌──────────┐      ┌──────────────┐
    │   HTTP   │      │   REST   │      │  Discovery  │
    │   API    │      │  Binding │      │  Endpoints  │
    │          │      │          │      │             │
    │ /wot/*   │      │ /rest/*  │      │ /wot/dir*   │
    └──────────┘      └──────────┘      └──────────────┘
          │                  │                  │
          └──────────────────┼──────────────────┘
                             │
                             ▼
          ┌────────────────────────────────────────┐
          │       External Systems & Clients       │
          │                                        │
          │  - WoT-compliant applications          │
          │  - Semantic search engines             │
          │  - IoT integrations (Matter, OCF)      │
          │  - RDF/Semantic web tools              │
          └────────────────────────────────────────┘
```

### Component Stack

```
Layer 5: External Integration
         ├─ Smart Home Platforms (Matter, Thread)
         ├─ Semantic Web Tools (SPARQL, Reasoning)
         └─ Enterprise IoT Systems

Layer 4: REST API & Discovery
         ├─ WoT REST Binding (Hypermedia)
         ├─ Thing Directory Service
         ├─ Semantic Search API
         └─ OpenHAB REST API

Layer 3: TD Processing & Storage
         ├─ Thing Description Generator
         ├─ TD Validation & Versioning
         ├─ Directory Registry (JSON)
         └─ JSON-LD Context Management

Layer 2: Automation Rules
         ├─ TD Generation Rules (.rules)
         ├─ State Change Handling
         ├─ Semantic Reasoning
         └─ Event Publishing

Layer 1: Semantic Annotation Layer
         ├─ OpenHAB Items (semantic.items)
         ├─ Semantic Metadata Framework
         ├─ SOSA/SSN Ontology Mapping
         └─ Custom IoT Vocabulary

Base: OpenHAB 4.x Core
      ├─ Item Registry
      ├─ MQTT Binding
      ├─ HTTP Transform Add-on
      └─ Persistence Service
```

---

## W3C WoT Standards Implementation

### Thing Description Mapping

```
OpenHAB Item                 →    WoT TD Component
─────────────────────────────────────────────────────────
Climate_Temperature          →    Thing.properties[]
  (read-only sensor)             (readOnly: true)

HVAC_Power_Module            →    Thing.actions[]
  (controllable actuator)        (safe: false)

Item state changes           →    Thing.events[]
  (observable)                   (subscribeevent)

Item.type, Item.label        →    TD.title, TD.description

Semantic metadata            →    @context, @semantics
(SOSA annotations)               (JSON-LD references)
```

### JSON-LD Context Hierarchy

```json
{
  "@context": [
    "//[0] Base WoT TD context (W3C)
    //    Defines: wot:, hctl:, sm:, saref:
    "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
    
    //[1] Semantic Sensor Network (SOSA/SSN)
    //    Defines: sosa:Sensor, sosa:ObservableProperty, etc.
    "http://localhost:8080/wot-contexts/sosa-context.jsonld",
    
    //[2] Custom IoT Vocabulary
    //    Defines: iot:, Building components, semantic types
    "http://localhost:8080/wot-contexts/iot-vocabulary.jsonld"
  ]
}
```

---

## Project Structure

```
12.2/
├── README.md                                  # This file
├── ARCHITECTURE.md                            # Detailed design
├── STANDARDS.md                               # W3C/SOSA/OCF compliance
│
├── openhab/
│   └── conf/
│       ├── items/
│       │   └── semantic.items              # Semantically annotated items
│       │                                    # with @semantics metadata
│       │
│       ├── rules/
│       │   └── wot_td_generation.rules     # Xtend rules for automatic
│       │                                    # TD generation & lifecycle
│       │
│       ├── metadata/
│       │   ├── semantic-metadata.json      # Semantic type definitions
│       │   └── ontology-mappings.json      # SOSA/SSN mappings
│       │
│       └── transform/
│           └── json-ld-contexts/           # Context files (served via HTTP)
│
├── td-generator/
│   ├── wot-generator.js                  # Core TD generator class
│   ├── generator-advanced.js             # Advanced semantic processing
│   └── td-builder.js                     # TD construction utilities
│
├── jsonld-contexts/
│   ├── wot-sosa-context.jsonld          # SOSA/SSN ontology context
│   ├── iot-vocabulary.jsonld            # IoT domain vocabulary
│   └── security-vocab.jsonld            # Security & authentication
│
├── td-directory/
│   ├── directory-service.js             # Directory implementation
│   ├── td-registry.json                 # Thing registry (persistent)
│   └── search-engine.js                 # Semantic search capability
│
├── api-docs/
│   ├── REST_API.md                      # Complete API specification
│   ├── example_td_temperature.json      # Example: Sensor Thing
│   ├── example_td_hvac.json            # Example: Actuator Thing
│   └── openapi-spec.yaml                # OpenAPI 3.0 specification
│
└── tests/
    ├── td-validation.test.js            # TD schema validation
    ├── directory-search.test.js         # Search functionality
    └── semantic-mapping.test.js         # Ontology mapping tests
```

---

## Key Features

### 1. Automatic Thing Description Generation

**Input:** OpenHAB semantic items with metadata
```java
Number:Temperature Climate_Temperature "..." 
    {
        semanticProperty=[
            "type"="sosa:ObservableProperty",
            "observedBy"="TemperatureSensor1",
            "phenomenon"="temperature"
        ]
    }
```

**Output:** W3C WoT Thing Description (JSON-LD)
```json
{
  "@context": ["https://www.w3.org/2019/wot/..."],
  "id": "http://localhost:8080/wot/things/Climate_Temperature",
  "title": "Temperature Sensor",
  "@semantics": {
    "type": "sosa:ObservableProperty",
    "observedBy": "TemperatureSensor1",
    "phenomenon": "temperature"
  },
  "properties": {
    "Climate_Temperature": { /* WoT property */  }
  }
}
```

### 2. Semantic Interoperability

**Ontologies Implemented:**
- **SOSA/SSN**: Sensor, Sensor Networks, Observations
- **Schema.org**: Common vocabulary for web data structures
- **Custom IoT Vocab**: Domain-specific concepts (Building, HVAC, Security)

**Semantic Examples:**
```
Temperature Sensor
├─ rdf:type sosa:Sensor
├─ sosa:observes sosa:ObservableProperty
└─ sosa:madeObservation [Temperature_Reading]
    ├─ sosa:hasSimpleResult 22.5
    ├─ sosa:resultTime 2026-03-26T10:30:00Z
    └─ sosa:madeBySensor thisTemperatureSensor

HVAC Actuator
├─ rdf:type sosa:Actuator
├─ sosa:actsOn iot:ClimateCondition
└─ sosa:results [Power_Actuation]
    ├─ sosa:resultTime 2026-03-26T10:30:15Z
    └─ sosa:madeBySampler thisActuator
```

### 3. WoT REST API with Discovery

**Endpoints:**
- `GET /wot/things` - List all things
- `GET /wot/things/{id}` - Get Thing Description
- `GET /wot/directory` - Thing registry
- `GET /wot directory/search?q=...` - Semantic search
- `GET /wot-contexts/{name}` - JSON-LD contexts
- `POST /wot/validate` - TD validation

### 4. Thing Description Directory Service

**Features:**
- Automatic registration on item creation
- Semantic indexing for fast search
- Type-based filtering (SOSA types)
- Capability-based discovery
- Version tracking & modification timestamps

### 5. JSON-LD Context Management

**Custom Contexts Provided:**
1. **SOSA Context** - Maps SOSA ontology to JSON
2. **IoT Vocabulary** - Domain-specific terms
3. **Security Vocabulary** - Auth & encryption

---

## Technical Implementation

### Thing Description Generation Algorithm

```
FOR EACH semantic_item IN openhabItems:
    1. Extract item metadata:
       - type, label, channels
       - semanticProperty annotations
       - iotMetadata tags
    
    2. Create TD base:
       - @context: [WoT, SOSA, Custom vocab]
       - id: http://localhost:8080/wot/things/{itemName}
       - title, description
    
    3. Generate properties:
       - Map item.acceptedDataTypes → JSON Schema type
       - readOnly based on channel presence
       - observable = true if has state change events
       - Add @semantics from metadata
    
    4. Generate actions (if writable):
       - name: set{ItemName}
       - input: mapped JSON Schema type
       - Add safe, idempotent flags
    
    5. Generate events (if observable):
       - name: {ItemName}Changed
       - data: mapped JSON Schema type
       - Add SSE subscription form
    
    6. Add security:
       - Default: nosec (no security)
       - Optional: Bearer token, Basic auth
    
    7. Add semantic links:
       - sosa:observedBy, sosa:actsOn references
       - Equivalence mappings
       - Related things
    
    8. Validate TD:
       - Check required fields
       - Verify at least 1 property/action/event
       - Validate JSON-LD context
    
    9. Register in directory:
       - Add entry to td-registry.json
       - Index by type, category, capability
       - Update modification timestamp
    
    10. Persist & expose:
        - Save TD to file system
        - Make available via REST API
        - Publish to SSE event stream
```

### Semantic Search Implementation

```
SearchQuery (q, type, category) 
    ↓
ForEachRegisteredThing:
    score = 0
    
    IF q matches title:
        score += 10
    IF q matches categories:
        score += 5
    
    IF type filters:
        IF thing matches type:
            score += 3
        ELSE:
            continue (skip)
    
    IF category filters:
        IF thing matches category:
            score += 2
        ELSE:
            continue (skip)
    
    IF score > 0:
        results.add(thing, score)
    
SortByScore(results, DESC)
Return Top(results, limit)
```

---

## Standards Compliance

### W3C Web of Things
- ✅ **Thing Description** (W3C WoT TD 1.1)
  - Required properties: @context, id, title, properties/actions/events
  - Security definitions
  - HATEOAS forms with operation types

- ✅ **Hypermedia Controls** (HCTL)
  - Form definitions with href, method, content type
  - Operation types: readproperty, writeproperty, invokeaction, subscribeevent

- ✅ **JSON-LD**
  - Proper @context usage
  - Semantic annotations (@semantics)
  - Multiple context stacking

### SOSA/SSN Ontology
- ✅ **Sensor/Actuator Types**
  - sosa:Sensor → Observable properties
  - sosa:Actuator → Actionable properties
  - ssn:Observation → Events

- ✅ **Observable Properties**
  - sosa:ObservableProperty
  - sosa:Phenomenon Mapping
  - sosa:makeObservation relationships

### OpenHAB Best Practices
- ✅ Semantic tagging (namespace:function:property)
- ✅ Metadata framework
- ✅ Item groups with semantic roles
- ✅ Location hierarchy

---

## Configuration & Setup

### Prerequisites
- OpenHAB 4.x or higher
- MQTT broker (Mosquitto) - reuse from 12.1
- HTTP binding enabled
- JSON Transform addon

### Installation

1. **Copy configuration files to OpenHAB:**
   ```bash
   cp conf/items/semantic.items /openhab/conf/items/
   cp conf/rules/wot_td_generation.rules /openhab/conf/rules/
   cp jsonld-contexts/* /openhab/conf/transform/
   ```

2. **Create TD directory:**
   ```bash
   mkdir -p /openhab/conf/thing-descriptions
   ```

3. **Update OpenHAB configuration** (optional):
   ```xml
   <!-- Enable JSON-LD contexts serving -->
   <!-- In services/basicui.cfg -->
   baseurl=http://localhost:8080
   ```

4. **Restart OpenHAB:**
   ```bash
   sudo systemctl restart openhab
   ```

5. **Verify setup:**
   ```bash
   # Check if items loaded
   curl http://localhost:8080/rest/items | grep Climate_Temperature
   
   # Check WoT API
   curl http://localhost:8080/wot/things
   
   # Verify TD generation
   ls /openhab/conf/thing-descriptions/
   ```

---

## Usage Examples

### JavaScript Client

```javascript
// Fetch all things
const response = await fetch('http://localhost:8080/wot/things');
const things = await response.json();

// Get specific Thing Description
const td = await fetch(
  'http://localhost:8080/wot/things/Climate_Temperature',
  { headers: { 'Accept': 'application/ld+json' } }
).then(r => r.json());

// Process semantic information
console.log('Temperature Phenomenon:', 
  td['@semantics'].phenomenon);
console.log('Observed by:', 
  td['@semantics'].observedBy);

// Subscribe to state changes
const eventSource = new EventSource(
  'http://localhost:8080/sse?topics=' +
  'smarthome/items/Climate_Temperature/statechanged'
);

eventSource.onmessage = event => {
  const stateData = JSON.parse(event.data);
  console.log('Temperature changed to:', stateData.value);
};

// Semantic search
const searchResults = await fetch(
  'http://localhost:8080/wot/directory/search?q=temperature&type=sosa:Sensor'
).then(r => r.json());
```

### CURL Examples

```bash
# List all things
curl http://localhost:8080/wot/things | jq .

# Get Thing as JSON-LD
curl -H "Accept: application/ld+json" \
  http://localhost:8080/wot/things/Climate_Temperature | jq .

# Search for sensors
curl "http://localhost:8080/wot/directory/search?q=temperature"

# Validate Thing Description
curl -X POST http://localhost:8080/wot/validate \
  -H "Content-Type: application/json" \
  -d @example_td_temperature.json

# List available contexts
curl http://localhost:8080/wot-contexts | jq .
```

### SPARQL Query (Semantic Reasoning)

```sparql
# Find all sensors observing temperature
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX iot: <http://iot.example.org/vocab/>

SELECT ?sensor ?phenomenon
WHERE {
  ?sensor rdf:type sosa:Sensor ;
          sosa:observes ?prop .
  ?prop sosa:hasPhenomenon ?phenomenon .
  
  FILTER(CONTAINS(str(?phenomenon), "temperature"))
}
```

---

## Verification Checklist

- [ ] OpenHAB 4.x running with MQTT
- [ ] Semantic items created with metadata
- [ ] WoT TD generation rules loaded
- [ ] REST API endpoints accessible
- [ ] Thing Directory registry created
- [ ] JSON-LD contexts being served
- [ ] Example TDs validate against WoT schema
- [ ] Semantic search functional
- [ ] Security definitions present in TDs
- [ ] SOSA/SSN annotations properly mapped

---

## References & Resources

### Standards & Specifications
- [W3C Web of Things Thing Description Spec](https://www.w3.org/TR/wot-thing-description11/)
- [W3C JSON-LD 1.1 Specification](https://www.w3.org/TR/json-ld11/)
- [W3C SOSA/SSN Ontology](https://www.w3.org/TR/vocab-ssn/)
- [OpenConnectivity Foundation (OCF/IoTivity)](https://openconnectivityfoundation.github.io/)
- [ONEAPI M2M (3GPP IoT)](https://www.etsi.org/deliver/etsi_ts/118100_118199/118112/03.03.01_60/ts_118112v030301p.pdf)
- [Matter IoT Standard](https://csa-iot.org/csa_iot_matter_specification/)

### Documentation
- [OpenHAB Documentation](https://www.openhab.org/docs/)
- [OpenHAB Semantic Model](https://www.openhab.org/docs/configuration/semantics/)
- [OpenHAB Metadata Framework](https://www.openhab.org/docs/configuration/metadata.html)
- [OpenHAB REST API](https://www.openhab.org/docs/apps/restdocs/)

### Tools & Libraries
- [JSON-LD Playground](https://json-ld.org/playground/)
- [W3C RDF Validator](https://www.w3.org/RDF/Validator/)
- [SPARQL Query Tools](https://sparql.all.org/)
- [Linked Data Tools](https://www.w3.org/tools/)

---

## Learning Outcomes

By completing this practical work, you will understand:

1. **Web of Things Standards**
   - W3C WoT architecture and Thing Descriptions
   - HATEOAS and hypermedia controls
   - Semantic web fundamentals

2. **Semantic Interoperability**
   - SOSA/SSN ontology modeling
   - JSON-LD context development
   - RDF and Linked Data concepts

3. **IoT System Design**
   - Device abstraction and uniform APIs
   - Semantic discovery mechanisms
   - Event-driven architecture

4. **Advanced OpenHAB Configuration**
   - Semantic tagging best practices
   - Metadata framework usage
   - Rules-based automation with Xtend

5. **Standards Compliance**
   - W3C WoT specification implementation
   - Ontology/vocabulary mapping
   - API contract definition (OpenAPI/REST)

---

## License & Attribution

This work is independently developed based on W3C standards and OpenHAB best practices. References to external standards can be found in the References section.

**Author:** Independent Research & Development  
**Date:** March 2026  
**Version:** 1.0.0
