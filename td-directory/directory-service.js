// ===============================================
// OpenHAB HTTP Transformation for WoT TD Directory
// Implements REST API endpoints for Thing retrieval
// ===============================================

(function() {
  'use strict';

  /**
   * TD Directory Service - handles all discovery and directory operations
   */
  class WoTTDDirectory {
    
    constructor(tdRegistryPath = '/openhab/conf/td-registry.json') {
      this.registryPath = tdRegistryPath;
      this.baseUrl = 'http://localhost:8080';
      this.tdPath = '/wot/things';
    }

    /**
     * Get all registered things (collection)
     */
    getAllThings(filters = {}) {
      const collection = {
        "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
        "type": "IndividualResourceCollection",
        "title": "OpenHAB WoT Things",
        "value": []
      };

      try {
        const registry = this.readRegistry();
        
        const things = registry.things || [];
        
        // Apply filters
        const filtered = things.filter(thing => {
          if (filters.type && !this.matchesType(thing, filters.type)) {
            return false;
          }
          if (filters.category && !this.matchesCategory(thing, filters.category)) {
            return false;
          }
          if (filters.search) {
            return this.matchesSearch(thing, filters.search);
          }
          return true;
        });

        filtered.forEach(thing => {
          collection.value.push({
            "@id": thing.id,
            "name": thing.title,
            "value": thing.href,
            "metadata": {
              "modified": thing.modified,
              "categories": thing.categories || [],
              "capabilities": thing.capabilities || []
            }
          });
        });

      } catch (e) {
        console.error("Error reading registry: " + e);
      }

      return JSON.stringify(collection);
    }

    /**
     * Get specific Thing Description
     */
    getThingDescription(thingId) {
      try {
        const registry = this.readRegistry();
        const thing = registry.things.find(t => 
          t.id.includes(thingId) || t.title === thingId
        );

        if (!thing) {
          return JSON.stringify({
            "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
            "error": "Thing not found: " + thingId,
            "status": 404
          });
        }

        return JSON.stringify({
          "@context": [
            "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
            this.baseUrl + "/wot-contexts/sosa-context.jsonld"
          ],
          "@id": thing.id,
          "name": thing.title,
          "description": "OpenHAB Thing",
          "base": this.baseUrl + "/rest",
          "links": [
            {
              "rel": "describedBy",
              "href": this.baseUrl + this.tdPath + "/" + thingId
            }
          ],
          "metadata": thing
        });

      } catch (e) {
        console.error("Error retrieving thing: " + e);
        return JSON.stringify({
          "error": "Internal server error",
          "status": 500
        });
      }
    }

    /**
     * Directory listing with metadata
     */
    getDirectory(filters = {}) {
      const directory = {
        "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
        "@type": "DirectoryService",
        "title": "OpenHAB WoT Thing Directory",
        "registrationEndpoint": this.baseUrl + this.tdPath + "/register",
        "things": [],
        "links": [
          {
            "rel": "self",
            "href": this.baseUrl + "/wot/directory"
          },
          {
            "rel": "search",
            "href": this.baseUrl + "/wot/directory/search{?q,type,category}"
          }
        ]
      };

      try {
        const registry = this.readRegistry();
        const things = registry.things || [];

        // Apply semantic search if query provided
        let filtered = things;
        if (filters.search) {
          filtered = things.filter(t => this.matchesSearch(t, filters.search));
        }
        if (filters.type) {
          filtered = filtered.filter(t => this.matchesType(t, filters.type));
        }

        filtered.forEach(thing => {
          directory.things.push({
            "@id": thing.id,
            "title": thing.title,
            "description": "OpenHAB item",
            "href": thing.href,
            "categories": thing.categories || [],
            "capabilities": thing.capabilities || [],
            "created": thing.created || new Date().toISOString(),
            "modified": thing.modified || new Date().toISOString()
          });
        });

        directory.lastUpdated = registry.lastUpdated || new Date().toISOString();
        directory.totalCount = filtered.length;

      } catch (e) {
        console.error("Error reading directory: " + e);
        directory.error = "Error reading directory";
      }

      return JSON.stringify(directory);
    }

    /**
     * Search things by semantic criteria
     */
    search(query = {}) {
      const result = {
        "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
        "query": query.q || "",
        "results": [],
        "totalResults": 0
      };

      try {
        const registry = this.readRegistry();
        const things = registry.things || [];

        // Semantic search
        const scored = things.map(thing => ({
          thing: thing,
          score: this.calculateRelevance(thing, query)
        }))
        .filter(item => item.score > 0)
        .sort((a, b) => b.score - a.score);

        const limit = query.limit || 20;
        
        scored.slice(0, limit).forEach(item => {
          result.results.push({
            "@id": item.thing.id,
            "title": item.thing.title,
            "href": item.thing.href,
            "relevance": item.score,
            "categories": item.thing.categories || []
          });
        });

        result.totalResults = scored.length;

      } catch (e) {
        console.error("Error searching: " + e);
        result.error = "Search error";
      }

      return JSON.stringify(result);
    }

    /**
     * Get things by semantic type (SOSA/SSN)
     */
    getBySemanticType(semanticType) {
      const result = {
        "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
        "semanticType": semanticType,
        "members": []
      };

      try {
        const registry = this.readRegistry();
        const things = registry.things || [];

        things.forEach(thing => {
          if (this.matchesType(thing, semanticType)) {
            result.members.push({
              "@id": thing.id,
              "title": thing.title,
              "href": thing.href
            });
          }
        });

      } catch (e) {
        console.error("Error retrieving by type: " + e);
        result.error = "Error retrieving things";
      }

      return JSON.stringify(result);
    }

    /**
     * Validate Thing Description
     */
    validateTD(tdJson) {
      const result = {
        "@context": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
        "valid": true,
        "errors": [],
        "warnings": [],
        "schemaVersion": "WoT-TD-1.1"
      };

      try {
        const td = typeof tdJson === 'string' ? JSON.parse(tdJson) : tdJson;

        // Required fields validation
        if (!td["@context"]) {
          result.errors.push("Missing required '@context' field");
        }
        if (!td["@id"] && !td["id"]) {
          result.errors.push("Missing required 'id' field");
        }
        if (!td.title) {
          result.errors.push("Missing required 'title' field");
        }

        // Check for at least one interaction pattern
        const hasProperties = td.properties && Object.keys(td.properties).length > 0;
        const hasActions = td.actions && Object.keys(td.actions).length > 0;
        const hasEvents = td.events && Object.keys(td.events).length > 0;

        if (!hasProperties && !hasActions && !hasEvents) {
          result.errors.push(
            "Thing must contain at least one property, action, or event"
          );
        }

        // Security validation
        if (!td.security && !td.securityDefinitions) {
          result.warnings.push("No security definitions specified");
        }

        result.valid = result.errors.length === 0;

      } catch (e) {
        result.valid = false;
        result.errors.push("Invalid JSON: " + e.message);
      }

      return JSON.stringify(result);
    }

    /**
     * Get available JSON-LD contexts
     */
    getContexts() {
      return JSON.stringify({
        "contexts": [
          {
            "name": "sosa-context",
            "href": this.baseUrl + "/wot-contexts/sosa-context.jsonld",
            "description": "Semantic Sensor Network and Observations ontology"
          },
          {
            "name": "iot-vocabulary",
            "href": this.baseUrl + "/wot-contexts/iot-vocabulary.jsonld",
            "description": "Custom IoT domain vocabulary"
          },
          {
            "name": "wot-td-context",
            "href": "https://www.w3.org/2019/wot/td-context-2019-11-28.jsonld",
            "description": "W3C Web of Things Thing Description context"
          }
        ]
      });
    }

    /**
     * Private helper methods
     */

    readRegistry() {
      // In real implementation, would read from file
      return {
        "things": [],
        "lastUpdated": new Date().toISOString(),
        "version": "1.0.0"
      };
    }

    matchesType(thing, type) {
      if (!thing.categories) return false;
      return thing.categories.some(cat => 
        cat.includes(type) || cat === type
      );
    }

    matchesCategory(thing, category) {
      return thing.categories && thing.categories.includes(category);
    }

    matchesSearch(thing, searchTerm) {
      const term = searchTerm.toLowerCase();
      return (
        thing.title.toLowerCase().includes(term) ||
        (thing.categories && thing.categories.some(c => 
          c.toLowerCase().includes(term)
        ))
      );
    }

    calculateRelevance(thing, query) {
      let score = 0;
      
      if (query.q) {
        const q = query.q.toLowerCase();
        if (thing.title.toLowerCase().includes(q)) score += 10;
        if (thing.categories && thing.categories.some(c => 
          c.toLowerCase().includes(q)
        )) score += 5;
      }

      if (query.type && this.matchesType(thing, query.type)) {
        score += 3;
      }

      if (query.category && this.matchesCategory(thing, query.category)) {
        score += 2;
      }

      return score;
    }
  }

  // Export
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = WoTTDDirectory;
  }

  return WoTTDDirectory;
})();
