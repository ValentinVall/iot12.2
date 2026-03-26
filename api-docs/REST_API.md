# WoT REST API Documentation

## Overview
This API exposes OpenHAB items as W3C Web of Things (WoT) Thing Descriptions, enabling semantic interoperability and standard-based IoT integration.

## Base URL
```
http://localhost:8080/wot
```

## Endpoints

### 1. Get All Things (Discovery)
**GET** `/wot/things`

Returns a list of all available Thing Descriptions with basic metadata.

**Response:**
```json
{
  "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
  "type": "Collection",
  "members": [
    {
      "id": "http://localhost:8080/wot/things/Climate_Temperature",
      "title": "Температура помещения",
      "href": "http://localhost:8080/wot/things/Climate_Temperature"
    }
  ],
  "modified": "2026-03-26T10:30:00Z"
}
```

**Query Parameters:**
- `type`: Filter by semantic type (e.g., `sosa:Sensor`, `sosa:Actuator`)
- `category`: Filter by device category (e.g., `climate`, `security`)
- `search`: Full-text search

---

### 2. Get Specific Thing Description
**GET** `/wot/things/{thingId}`

Returns the complete WoT Thing Description for a specific item.

**Parameters:**
- `thingId`: Name of the OpenHAB item

**Response:**
```json
{
  "@context": [
    "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
    "http://localhost:8080/wot-contexts/sosa-context.jsonld"
  ],
  "type": ["Thing"],
  "id": "http://localhost:8080/wot/things/Climate_Temperature",
  "title": "Температура помещения",
  "base": "http://localhost:8080/rest",
  "properties": {
    "Climate_Temperature": {
      "title": "Measurement",
      "type": "number",
      "readOnly": true,
      "observable": true,
      "forms": [
        {
          "href": "/items/Climate_Temperature/state",
          "contentType": "application/json",
          "op": "readproperty"
        }
      ]
    }
  },
  "events": {
    "Climate_TemperatureChanged": {
      "title": "State Changed",
      "data": { "type": "number" },
      "forms": [
        {
          "href": "/sse?topics=smarthome/items/Climate_Temperature/statechanged",
          "contentType": "text/event-stream",
          "op": "subscribeevent"
        }
      ]
    }
  },
  "security": ["nosec"]
}
```

**Content Negotiation:**
- `Accept: application/json` - Returns plain JSON
- `Accept: application/ld+json` - Returns JSON-LD with full context

---

### 3. Thing Directory/Registry
**GET** `/wot/directory`

Lists all registered things with metadata for discovery and filtering.

**Response:**
```json
{
  "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
  "type": "DirectoryService",
  "registrationEndpoint": "http://localhost:8080/wot/directory/register",
  "things": [
    {
      "id": "http://localhost:8080/wot/things/Climate_Temperature",
      "title": "Температура помещения",
      "description": "Indoor temperature measurement",
      "href": "http://localhost:8080/wot/things/Climate_Temperature",
      "categories": ["sosa:Sensor", "TemperatureSensor"],
      "capabilities": ["readProperty", "subscribeEvent"],
      "created": "2026-03-26T10:00:00Z",
      "modified": "2026-03-26T10:30:00Z"
    }
  ],
  "lastUpdated": "2026-03-26T10:30:00Z",
  "totalCount": 7
}
```

**Query Parameters:**
- `type`: Filter by semantic type (e.g., `sosa:Sensor`)
- `category`: Filter by category
- `capability`: Filter by capability (e.g., `readProperty`, `invokeAction`)
- `modified_after`: ISO8601 timestamp

---

### 4. Search Things
**GET** `/wot/directory/search`

Perform semantic search across Thing Descriptions.

**Query Parameters:**
- `q`: Search query (searches in title, description, categories)
- `type`: Filter by semantic type
- `location`: Filter by physical location
- `limit`: Max results (default: 20)

**Response:**
```json
{
  "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
  "results": [
    {
      "id": "http://localhost:8080/wot/things/Climate_Temperature",
      "title": "Температура помещения",
      "score": 0.95,
      "href": "http://localhost:8080/wot/things/Climate_Temperature"
    }
  ],
  "totalResults": 1,
  "executionTime": "42ms"
}
```

---

### 5. Get Thing by Semantic Type
**GET** `/wot/things?semanticType={type}`

Find all things matching a specific semantic type (SOSA/SSN ontology).

**Response:**
```json
{
  "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
  "semanticType": "sosa:Sensor",
  "members": [
    {
      "id": "http://localhost:8080/wot/things/Climate_Temperature",
      "href": "http://localhost:8080/wot/things/Climate_Temperature"
    },
    {
      "id": "http://localhost:8080/wot/things/Climate_Humidity",
      "href": "http://localhost:8080/wot/things/Climate_Humidity"
    }
  ]
}
```

---

### 6. Get JSON-LD Context
**GET** `/wot-contexts/{contextName}`

Retrieve custom JSON-LD contexts for semantic annotations.

**Parameters:**
- `contextName`: Context file name (e.g., `sosa-context`, `iot-vocabulary`)

**Supported Contexts:**
- `sosa-context.jsonld` - SOSA/SSN ontology mappings
- `iot-vocabulary.jsonld` - Custom IoT vocabulary
- `wot-td-context.jsonld` - WoT Thing Description base context

---

### 7. List All JSON-LD Contexts
**GET** `/wot-contexts`

Returns available JSON-LD contexts.

**Response:**
```json
{
  "contexts": [
    {
      "name": "sosa-context",
      "href": "/wot-contexts/sosa-context.jsonld",
      "description": "Semantic Sensor Network and Observations ontology"
    },
    {
      "name": "iot-vocabulary",
      "href": "/wot-contexts/iot-vocabulary.jsonld",
      "description": "Custom IoT domain vocabulary"
    }
  ]
}
```

---

### 8. Validate Thing Description
**POST** `/wot/validate`

Validate a Thing Description against WoT schema.

**Request:**
```json
{
  "td": {
    "@context": "...",
    "type": ["Thing"],
    "id": "...",
    "title": "..."
  }
}
```

**Response:**
```json
{
  "valid": true,
  "errors": [],
  "warnings": [],
  "schemaVersion": "WoT-TD-1.1"
}
```

---

### 9. Get Thing Metadata
**GET** `/wot/things/{thingId}/metadata`

Retrieve semantic metadata and annotations for a thing.

**Response:**
```json
{
  "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
  "id": "http://localhost:8080/wot/things/Climate_Temperature",
  "semanticType": "sosa:ObservableProperty",
  "observedBy": "TemperatureSensor1",
  "phenomenon": "temperature",
  "unitOfMeasure": "Celsius",
  "location": "Building/Room-101",
  "tags": ["climate", "sensor", "observable"]
}
```

---

## Authentication

### No Security (Default)
```
GET /wot/things HTTP/1.1
```

### Bearer Token (JWT)
```
GET /wot/things HTTP/1.1
Authorization: Bearer <JWT_TOKEN>
```

### HTTP Basic
```
GET /wot/things HTTP/1.1
Authorization: Basic <BASE64_CREDENTIALS>
```

---

## Content Types

The API supports content negotiation:

```
Accept: application/json                    (Plain JSON)
Accept: application/ld+json                 (JSON-LD)
Accept: application/turtle                  (RDF Turtle)
Accept: application/rdf+xml                 (RDF/XML)
```

---

## Example Usage

### JavaScript (Fetch)
```javascript
// Get all things
fetch('http://localhost:8080/wot/things')
  .then(r => r.json())
  .then(data => console.log(data));

// Get specific Thing Description
fetch('http://localhost:8080/wot/things/Climate_Temperature', {
  headers: { 'Accept': 'application/ld+json' }
})
  .then(r => r.json())
  .then(td => {
    console.log('Thing Description:', td);
    // Process WoT TD
  });

// Search
fetch('http://localhost:8080/wot/directory/search?q=temperature&type=sosa:Sensor')
  .then(r => r.json())
  .then(results => console.log(results));
```

### CURL
```bash
# List all things
curl http://localhost:8080/wot/things

# Get Thing Description with JSON-LD
curl -H "Accept: application/ld+json" \
  http://localhost:8080/wot/things/Climate_Temperature

# Search
curl "http://localhost:8080/wot/directory/search?q=humidity"

# Validate TD
curl -X POST http://localhost:8080/wot/validate \
  -H "Content-Type: application/json" \
  -d @thing-description.json
```

---

## HTTP Status Codes

- `200 OK` - Request successful
- `201 Created` - Thing registered successfully
- `204 No Content` - Request processed, no response body
- `400 Bad Request` - Invalid request parameters
- `401 Unauthorized` - Authentication required
- `403 Forbidden` - Access denied
- `404 Not Found` - Thing not found
- `409 Conflict` - Resource already exists
- `500 Internal Server Error` - Server error

---

## Links

- [W3C Web of Things](https://www.w3.org/WoT/)
- [WoT Thing Description](https://www.w3.org/TR/wot-thing-description/)
- [SOSA/SSN Ontology](https://www.w3.org/TR/vocab-ssn/)
- [OpenHAB REST API](https://www.openhab.org/docs/apps/restdocs/)
- [JSON-LD 1.1](https://www.w3.org/TR/json-ld11/)
