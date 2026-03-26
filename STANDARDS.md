# Standards Documentation - Semantic IoT (12.2)

## Overview

This document details the W3C, IETF, and semantic web standards implemented in this Semantic IoT system.

---

## W3C Web of Things (WoT) Standard

### 1. Thing Description (TD) 1.1 Specification

**Standard:** [W3C WoT Thing Description](https://www.w3.org/TR/wot-thing-description11/)

#### Core Components

**Required Fields:**
```json
{
  "@context": ["https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld"],
  "id": "urn:uuid:...",
  "title": "Thing Title",
  "properties": {},
  "actions": {},
  "events": {}
}
```

**Optional Fields:**
```json
{
  "description": "...",
  "version": { "instance": "1.0" },
  "base": "http://localhost:8080/rest",
  "security": ["nosec"],
  "securityDefinitions": {},
  "links": [],
  "schemaDefinitions": {}
}
```

#### Property Definition

```json
"properties": {
  "propertyName": {
    "title": "Property Title",
    "description": "...",
    "type": "number" | "string" | "boolean" | "object" | "array",
    "readOnly": true,        // Sensor (read-only)
    "writeOnly": false,      // Actuator (write-only)
    "observable": true,      // Can emit events
    "unit": "Celsius",       // Optional unit
    "minimum": -50,          // Numeric constraints
    "maximum": 60,
    "enum": ["ON", "OFF"],   // Value constraints
    "default": 20,
    "forms": [
      {
        "href": "/items/Climate_Temperature/state",
        "contentType": "application/json",
        "op": "readproperty",
        "htv:methodName": "GET"
      }
    ]
  }
}
```

#### Action Definition

```json
"actions": {
  "actionName": {
    "title": "Action Title",
    "description": "...",
    "input": {
      "type": "object",
      "properties": {
        "param1": { "type": "string" }
      },
      "required": ["param1"]
    },
    "output": {
      "type": "boolean"
    },
    "safe": false,      // Has side effects
    "idempotent": true, // Can be repeated safely
    "forms": [
      {
        "href": "/items/HVAC_Power_Module/command",
        "contentType": "application/json",
        "op": "invokeaction",
        "htv:methodName": "POST"
      }
    ]
  }
}
```

#### Event Definition

```json
"events": {
  "eventName": {
    "title": "Event Title",
    "description": "...",
    "data": {
      "type": "number",
      "description": "Event payload"
    },
    "forms": [
      {
        "href": "/sse?topics=smarthome/items/...",
        "contentType": "text/event-stream",
        "op": "subscribeevent",
        "subprotocol": "sse"
      }
    ]
  }
}
```

#### Security Definition

```json
"security": ["nosec_sc", "basic_sc"],
"securityDefinitions": {
  "nosec_sc": {
    "scheme": "nosec"
  },
  "basic_sc": {
    "scheme": "basic",
    "description": "HTTP Basic Authentication"
  },
  "bearer_sc": {
    "scheme": "bearer",
    "bearerFormat": "jwt",
    "description": "JWT Bearer Token"
  },
  "oauth2_sc": {
    "scheme": "oauth2",
    "flow": "code",
    "authorization": "https://auth.example.com/oauth/authorize",
    "token": "https://auth.example.com/oauth/token",
    "scopes": ["read", "write"]
  }
}
```

### 2. Hypermedia Controls (HCTL)

**Standard:** [WoT Hypermedia Controls](https://www.w3.org/2019/wot/hypermedia)

#### Form Structure

```json
{
  "href": "/items/Climate_Temperature/state",
  "contentType": "application/json",
  "op": "readproperty" | "writeproperty" | "invokeaction" | "subscribeevent",
  "htv:methodName": "GET" | "PUT" | "POST" | "DELETE",
  "security": ["nosec_sc"],
  "scopes": [],
  "response": {
    "contentType": "application/json"
  }
}
```

#### Operation Types

| Operation | Method | Semantics |
|-----------|--------|-----------|
| `readproperty` | GET | Read current property value |
| `writeproperty` | PUT | Set property value |
| `observeproperty` | GET (WebSocket/SSE) | Subscribe to state changes |
| `invokeaction` | POST | Execute an action |
| `subscribeevent` | WebSocket/SSE | Subscribe to events |
| `unsubscribeevent` | N/A | Cancel subscription |

### 3. JSON-LD Context in WoT

**Standard:** [JSON-LD 1.1 W3C Specification](https://www.w3.org/TR/json-ld11/)

#### Context Structure

```json
{
  "@context": [
    {
      "@vocab": "https://www.w3.org/2019/wot/json-schema#",
      "wot": "https://www.w3.org/2019/wot/thing-description#",
      "sosa": "http://www.w3.org/ns/sosa/",
      "schema": "https://schema.org/"
    },
    "http://example.org/vocab/iot-context.jsonld"
  ]
}
```

#### Vocabulary Mapping

```json
{
  "@context": {
    "title": "@type",
    "description": "http://schema.org/description",
    "properties": "http://www.w3.org/ns/wot#properties",
    "readOnly": {
      "@id": "http://www.w3.org/ns/wot#readOnly",
      "@type": "http://www.w3.org/2001/XMLSchema#boolean"
    }
  }
}
```

---

## SOSA/SSN Ontology

### Standards

- **SOSA:** [Semantic Observations, Actuations, Sensors](https://www.w3.org/TR/vocab-ssn/)
- **SSN:** [Semantic Sensor Network Ontology](https://www.w3.org/ns/ssn/)

### Core Classes & Relationships

#### Sensor (Observable)

```
sosa:Sensor
├─ Observes: sosa:ObservableProperty
├─ Produces: sosa:Observation
└─ Example: Temperature_Sensor

sosa:Observation
├─ madeBySensor: sosa:Sensor
├─ observedProperty: sosa:ObservableProperty
├─ hasResult: (actual value)
├─ resultTime: (timestamp)
└─ madePhenomenon: sosa:Phenomenon
```

#### Actuator (Controllable)

```
sosa:Actuator
├─ Acts on: sosa:ActuableProperty
├─ Produces: sosa:Actuation
└─ Example: HVAC_Power_Module

sosa:Actuation
├─ madeBySampler: sosa:Actuator
├─ actsOn: sosa:ActuableProperty
├─ resultTime: (timestamp)
└─ hasStartTime: (if applicable)
```

#### Observable Property

```
sosa:ObservableProperty
├─ Phenomenon: (temperature, humidity, etc.)
├─ Unit: (Celsius, %, etc.)
└─ IsObservedBy: sosa:Sensor

Example TTL:
```

```turtle
:Climate_Temperature a sosa:ObservableProperty ;
  sosa:hasPhenomenon :temperature ;
  sosa:unitOfMeasure <http://qudt.org/vocab/unit/DEG_C> .

:TemperatureSensor1 a sosa:Sensor ;
  sosa:observes :Climate_Temperature ;
  rdfs:label "Temperature Sensor 1" .
```

#### Complete SOSA Graph Example

```turtle
# Sensor Observation Graph
:observation1 a sosa:Observation ;
  sosa:madeBySensor :TemperatureSensor1 ;
  sosa:observedProperty :Climate_Temperature ;
  sosa:hasPhenomenon :TemperaturePhenomenon ;
  sosa:resultTime "2026-03-26T10:30:00Z"^^xsd:dateTime ;
  sosa:hasSimpleResult 22.5 .

:TemperatureSensor1 a sosa:Sensor ;
  sosa:observes :Climate_Temperature ;
  rdfs:label "Temperature Sensor 1" ;
  ssn:hasProperty :SensorAccuracy ;
  ssn:inDeployment :BuildingDeployment .

:Climate_Temperature a sosa:ObservableProperty ;
  sosa:hasPhenomenon :TemperaturePhenomenon ;
  sosa:unitOfMeasure unit:DEG_C .

# Actuator Control Graph
:actuation1 a sosa:Actuation ;
  sosa:madeBySampler :HVACActuator1 ;
  sosa:actsOn :ClimateCondition ;
  sosa:resultTime "2026-03-26T10:30:15Z"^^xsd:dateTime ;
  sosa:hasResult "ON"^^xsd:string .

:HVACActuator1 a sosa:Actuator ;
  sosa:actsOn :ClimateCondition ;
  rdfs:label "HVAC Power Module" ;
  ssn:controls :Climate_Temperature .
```

### Mapping to WoT TD

| SOSA | WoT TD | JSON Example |
|------|--------|--------------|
| `sosa:Sensor` | `Thing` with read-only properties | `"readOnly": true` |
| `sosa:Actuator` | `Thing` with actions | `"op": "invokeaction"` |
| `sosa:observes` | Property metadata | `"@semantics": {"observedBy": "..."}` |
| `sosa:actsOn` | Action metadata | `"@semantics": {"actsOn": "..."}` |
| `sosa:Observation` | Event | `"op": "subscribeevent"` |
| `sosa:Actuation` | Action result | Action output schema |

---

## OpenConnectivity Foundation (OCF) Standard

### OCF IoT Schema Vocabulary

**Standard:** [Open Connectivity Foundation Smart Home Device Schema](https://openconnectivityfoundation.github.io/core/iot-data-models.html)

#### Device Categories

```
ocf:Device
├─ ocf:Sensor
├─ ocf:Actuator
├─ ocf:Controller
└─ ocf:Hybrid
```

#### OIC Resource Types

```
oic.r.temperature         → Temperature Sensor
oic.r.humidity            → Humidity Sensor
oic.r.switch.binary       → Binary Switch
oic.r.light.brightness    → Dimmable Light
oic.r.securitydoor        → Door/Contact Sensor
oic.r.battery             → Battery Level
```

#### Mapping to OpenHAB

```java
// OpenHAB Item Type → OCF Resource Type
Number:Temperature     → oic.r.temperature
Number:Dimensionless   → oic.r.humidity
Switch                 → oic.r.switch.binary
Contact                → oic.r.securitydoor
Number:Battery         → oic.r.battery
```

---

## Matter Alliance Standard

### Matter Protocol

**Standard:** [Matter 1.3 Specification](https://csa-iot.org/)

#### Device Communication

```
OpenHAB Thing Description
    ↓
Matter Bridge Adapter (if converting to Matter)
    ↓
Matter Thing Type
    ↓
Device Over Thread/WiFi/Bluetooth
```

#### Clustering

```
Matter Endpoints
├─ Endpoint 1: Root (Device Info)
├─ Endpoint 2: Sensor (Clusters)
│   ├─ Temperature Measurement
│   ├─ Relative Humidity
│   └─ Battery Information
└─ Endpoint 3: Actuator (Clusters)
    ├─ On/Off
    ├─ Level Control
    └─ Color Control
```

---

## IETF Standards

### RFC 7231 - HTTP Semantics

**Methods Used:**
- `GET` - Retrieve resource
- `PUT` - Update resource
- `POST` - Create/Execute
- `DELETE` - Remove resource

### RFC 8288 - Web Linking

Used for HATEOAS links in TD:

```json
{
  "rel": "self",
  "href": "http://localhost:8080/wot/things/Climate_Temperature",
  "type": "application/ld+json"
}
```

### RFC 7515 - JSON Web Signature (JWS)

For JWT security:

```json
{
  "alg": "HS256",
  "typ": "JWT"
}.{
  "sub": "user",
  "iat": 1516239022
}.signature
```

---

## Schema.org Integration

### Properties Used

```json
{
  "schema:name": "Thing Name",
  "schema:description": "Description",
  "schema:manufacturer": "Manufacturer",
  "schema:model": "Model Number",
  "schema:location": "Building/Room",
  "schema:dateCreated": "2026-03-26T10:00:00Z",
  "schema:dateModified": "2026-03-26T10:30:00Z",
  "schema:url": "http://example.org",
  "schema:version": "1.0.0"
}
```

---

## Implementation Compliance Checklist

### W3C WoT TD 1.1
- [x] Proper `@context` usage
- [x] Required fields: `id`, `title`, properties/actions/events
- [x] Interaction affordances with forms
- [x] Security definitions
- [x] HATEOAS links
- [x] JSON Schema for data types
- [x] Semantic annotations via `@semantics`

### SOSA/SSN
- [x] `sosa:Sensor` → Read-only properties
- [x] `sosa:Actuator` → Invokable actions
- [x] `sosa:ObservableProperty` → Phenomenon mapping
- [x] Observation/Actuation timestamps
- [x] Semantic relationships in JSON-LD

### JSON-LD 1.1
- [x] Valid `@context` URIs
- [x] Namespace declarations
- [x] Property mapping
- [x] Type annotations
- [x] Context stacking/composition

### OpenHAB Best Practices
- [x] Semantic tagging with namespace
- [x] Metadata framework usage
- [x] Item groups with semantic roles
- [x] Location hierarchy

---

## Equivalence Mapping

### Item Type → JSON Schema Type

```java
Switch              → boolean
Dimmer              → number (0-100)
Number              → number
Number:Temperature  → number (with unit)
String              → string
Contact             → boolean (OPEN/CLOSED)
DateTime            → string (ISO8601)
Color               → string (RGB format)
Location            → object (latitude, longitude)
```

### Item State → Security Scheme

```
readOnly property  → nosec (no authentication needed)
actionable actuator → bearer (optional JWT)
sensor with data   → basic (auth may be required)
```

---

## References & Links

### W3C Standards
- [W3C Web of Things](https://www.w3.org/WoT/)
- [Thing Description Spec](https://www.w3.org/TR/wot-thing-description11/)
- [JSON-LD 1.1](https://www.w3.org/TR/json-ld11/)
- [SOSA/SSN Ontology](https://www.w3.org/TR/vocab-ssn/)

### Industry Standards
- [Open Connectivity Foundation](https://openconnectivityfoundation.org/)
- [Connectivity Standards Alliance (Matter)](https://csa-iot.org/)
- [OneM2M](https://www.onem2m.org/)
- [IETF RFCs](https://www.ietf.org/)

### Tools & Validators
- [JSON-LD Playground](https://json-ld.org/playground/)
- [RDF Validator](https://www.w3.org/RDF/Validator/)
- [SPARQL Query Tools](https://sparql.all.org/)
- [Linked Data Platform](https://www.w3.org/TR/ldp/)

---

**Version:** 1.0.0  
**Last Updated:** March 26, 2026
