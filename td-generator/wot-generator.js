// ============================================
// WoT Thing Description Generator for OpenHAB
// Transforms semantic items into W3C WoT TDs
// ============================================

(function() {
  'use strict';

  /**
   * Generates W3C Thing Description from OpenHAB item metadata
   * Implements proper JSON-LD contexts and security definitions
   */
  class WoTThingDescriptionGenerator {
    
    constructor(config = {}) {
      this.baseUrl = config.baseUrl || 'http://localhost:8080';
      this.apiPath = config.apiPath || '/rest';
      this.tdPath = config.tdPath || '/wot/things';
      this.title = config.title || 'OpenHAB IoT System';
      this.version = config.version || '1.0.0';
    }

    /**
     * Generate Thing Description for a semantic item
     */
    generateThingDescription(item) {
      const td = {
        "@context": [
          "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
          this.baseUrl + "/wot-contexts/sosa-context.jsonld",
          this.baseUrl + "/wot-contexts/iot-vocabulary.jsonld"
        ],
        "type": ["Thing"],
        "id": `${this.baseUrl}/wot/things/${item.name}`,
        "title": item.label || item.name,
        "base": `${this.baseUrl}${this.apiPath}`,
        "securityDefinitions": this.generateSecurityDefinitions(),
        "security": ["nosec_sc"],
        "properties": {},
        "actions": {},
        "events": {},
        "links": this.generateLinks(item),
        "version": {
          "instance": this.version
        }
      };

      // Add semantic annotations
      if (item.semanticProperty) {
        td["@semantics"] = item.semanticProperty;
      }

      // Generate properties based on item type
      this.populateProperties(td, item);

      // Generate actions for writable items
      this.populateActions(td, item);

      // Generate events for observable items
      this.populateEvents(td, item);

      // Add JSON-LD context
      if (item.iotMetadata) {
        td["_metadata"] = item.iotMetadata;
      }

      return td;
    }

    /**
     * Populate properties based on item characteristics
     */
    populateProperties(td, item) {
      const isReadable = !item.readOnly && item.channel;
      
      if (isReadable) {
        td.properties[item.name] = {
          "title": item.label || item.name,
          "description": item.description || `Property from ${item.name}`,
          "readOnly": item.readOnly === "true" || !item.hasWriteChannel,
          "observable": true,
          "type": this.getMappedType(item.itemType),
          "forms": [
            {
              "href": `/items/${item.name}/state`,
              "contentType": "application/json",
              "op": "readproperty",
              "htv:methodName": "GET"
            }
          ]
        };

        // Add semantic information
        if (item.semanticProperty) {
          td.properties[item.name]["@semantics"] = item.semanticProperty;
        }

        // Add value constraints
        if (item.itemType.includes("Number")) {
          td.properties[item.name]["type"] = "number";
          if (item.minimum) td.properties[item.name]["minimum"] = parseFloat(item.minimum);
          if (item.maximum) td.properties[item.name]["maximum"] = parseFloat(item.maximum);
        }
      }
    }

    /**
     * Populate actions for actuator items
     */
    populateActions(td, item) {
      const isWritable = !item.readOnly || (item.channel && item.channel.includes(">"));
      
      if (isWritable && (item.itemType === "Switch" || item.itemType.includes("Dimmer"))) {
        td.actions[`set${item.name}`] = {
          "title": `Set ${item.label || item.name}`,
          "description": `Control action for ${item.name}`,
          "input": {
            "type": this.getMappedType(item.itemType),
            "description": `New value for ${item.name}`
          },
          "forms": [
            {
              "href": `/items/${item.name}`,
              "contentType": "application/json",
              "op": "invokeaction",
              "htv:methodName": "POST"
            }
          ]
        };

        if (item.semanticProperty) {
          td.actions[`set${item.name}`]["@semantics"] = item.semanticProperty;
        }
      }
    }

    /**
     * Populate events for observable items
     */
    populateEvents(td, item) {
      if (item.observable === "true" || item.channel) {
        td.events[`${item.name}Changed`] = {
          "title": `${item.label || item.name} Changed`,
          "description": `Event triggered when ${item.name} state changes`,
          "data": {
            "type": this.getMappedType(item.itemType),
            "description": `New value of ${item.name}`
          },
          "forms": [
            {
              "href": `/sse?topics=smarthome/items/${item.name}/statechanged`,
              "contentType": "text/event-stream",
              "op": "subscribeevent",
              "subprotocol": "sse"
            }
          ]
        };

        if (item.semanticProperty) {
          td.events[`${item.name}Changed`]["@semantics"] = item.semanticProperty;
        }
      }
    }

    /**
     * Generate security definitions following W3C WoT spec
     */
    generateSecurityDefinitions() {
      return {
        "nosec_sc": {
          "scheme": "nosec"
        },
        "bearer_sc": {
          "scheme": "bearer",
          "bearerFormat": "jwt",
          "description": "JWT bearer token authentication"
        },
        "basic_sc": {
          "scheme": "basic",
          "description": "HTTP Basic authentication"
        }
      };
    }

    /**
     * Generate HATEOAS links
     */
    generateLinks(item) {
      return [
        {
          "rel": "type",
          "href": "https://www.w3.org/2019/wot/thing-description#Thing",
          "type": "application/ld+json"
        },
        {
          "rel": "saref:isControlledBy",
          "href": `${this.baseUrl}${this.apiPath}/items/${item.name}/metadata/semanticProperty`,
          "type": "application/ld+json"
        },
        {
          "rel": "self",
          "href": `${this.baseUrl}${this.tdPath}/${item.name}`,
          "type": "application/ld+json"
        },
        {
          "rel": "describedBy",
          "href": `${this.baseUrl}${this.tdPath}/${item.name}/schema`,
          "type": "application/json-schema"
        }
      ];
    }

    /**
     * Map OpenHAB item types to JSON Schema types
     */
    getMappedType(itemType) {
      const typeMap = {
        'Switch': 'boolean',
        'Dimmer': 'number',
        'Number': 'number',
        'Number:Temperature': 'number',
        'Number:Dimensionless': 'integer',
        'String': 'string',
        'Contact': 'boolean',
        'DateTime': 'string',
        'Location': 'object',
        'Image': 'string',
        'Player': 'string',
        'Rollershutter': 'integer',
        'Color': 'string'
      };
      return typeMap[itemType] || 'object';
    }

    /**
     * Convert item to JSON-LD with semantic annotations
     */
    toJsonLD(item, thingDescription) {
      return {
        "@context": thingDescription["@context"],
        "@id": thingDescription.id,
        "@type": "wot:Thing",
        "name": thingDescription.title,
        "description": item.description,
        "properties": thingDescription.properties,
        "actions": thingDescription.actions,
        "events": thingDescription.events,
        "_item": {
          "name": item.name,
          "label": item.label,
          "category": item.category,
          "type": item.itemType,
          "tags": item.tags || []
        }
      };
    }

    /**
     * Validate TD against WoT schema
     */
    validateThingDescription(td) {
      const errors = [];
      
      if (!td.id) errors.push("Missing required 'id' field");
      if (!td.title) errors.push("Missing required 'title' field");
      if (!td["@context"]) errors.push("Missing required '@context' field");
      
      if (Object.keys(td.properties).length === 0 &&
          Object.keys(td.actions).length === 0 &&
          Object.keys(td.events).length === 0) {
        errors.push("Thing Description must have at least one property, action, or event");
      }

      return {
        valid: errors.length === 0,
        errors: errors
      };
    }

    /**
     * Generate directory entry for TD
     */
    generateDirectoryEntry(td) {
      return {
        "title": td.title,
        "id": td.id,
        "description": td.description || "IoT Thing",
        "created": new Date().toISOString(),
        "modified": new Date().toISOString(),
        "base": td.base,
        "categories": this.extractCategories(td),
        "capabilities": this.extractCapabilities(td),
        "href": this.baseUrl + this.tdPath + "/" + td.id.split('/').pop(),
        "security": td.security || ["nosec_sc"]
      };
    }

    /**
     * Extract semantic categories from TD
     */
    extractCategories(td) {
      const categories = new Set();
      
      if (td["@semantics"]) {
        if (td["@semantics"]["type"]) {
          categories.add(td["@semantics"]["type"]);
        }
      }

      Object.values(td.properties || {}).forEach(prop => {
        if (prop["@semantics"] && prop["@semantics"]["type"]) {
          categories.add(prop["@semantics"]["type"]);
        }
      });

      return Array.from(categories);
    }

    /**
     * Extract capabilities from TD
     */
    extractCapabilities(td) {
      const capabilities = [];
      
      if (Object.keys(td.properties || {}).length > 0) {
        capabilities.push("readProperty");
      }
      if (Object.keys(td.actions || {}).length > 0) {
        capabilities.push("invokeAction");
      }
      if (Object.keys(td.events || {}).length > 0) {
        capabilities.push("subscribeEvent");
      }

      return capabilities;
    }
  }

  // Export for use in OpenHAB transforms
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = WoTThingDescriptionGenerator;
  }

  return WoTThingDescriptionGenerator;
})();
