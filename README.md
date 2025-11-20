# Client Search Tool

Ruby CLI tool and REST API to search clients by name/email and identify duplicate emails.

## Setup and Usage

```bash
rbenv install # will install ruby version from .ruby-version
bundle install
chmod +x bin/client_search
```

## CLI Usage

### Basic Search
```bash
bin/client_search search "john"
```

### Field-Specific Search
```bash
# Search by full_name only
bin/client_search search --full_name "john"

# Search by email only
bin/client_search search --email "gmail.com"
```

### Custom JSON File
```bash
bin/client_search search "john" --file custom.json
bin/client_search duplicates --file custom.json
```

### Find Duplicates
```bash
bin/client_search duplicates
```

### Start REST API Server
```bash
bin/client_search server
bin/client_search server --port 3000
bin/client_search server --file custom.json --port 3000
```

## REST API

### Endpoints

#### Health Check
```bash
GET /health
```

#### Search Clients
```bash
GET /clients?q=<query>
GET /clients?q=<query>&field=<field>
GET /clients  # Returns all clients
```

Examples:
```bash
curl http://localhost:4567/clients?q=john
curl http://localhost:4567/clients?q=gmail.com&field=email
```

#### Get Client by ID
```bash
GET /clients/:id
```

Example:
```bash
curl http://localhost:4567/clients/1
```

#### Find Duplicates
```bash
GET /duplicates
```

Example:
```bash
curl http://localhost:4567/duplicates
```

## Features

- ✅ **Dynamic Field Search**: Search by `--full_name` or `--email` fields
- ✅ **Custom JSON File Input**: Use `--file` flag to specify custom JSON files
- ✅ **REST API**: Full REST API with Sinatra for programmatic access
- ✅ **Large File Support**: Streaming/chunked reading for files > 10MB
- ✅ **Performance Optimizations**: 
  - Chunked file reading for large files
  - File modification caching in API server
  - Efficient search algorithms

## Assumptions and Decisions Made

-   Search is case-insensitive.
-   Supports searching by `full_name`, `email`, or across all fields.
-   Input JSON must be valid.
-   Default dataset is `data/clients.json`.
-   Files larger than 10MB use chunked reading for better memory efficiency.
-   API server caches file contents and reloads on file modification.

## Automated Tests

-   Includes tests for edge cases.
-   Includes negative (failure) scenarios.
-   Covers: loader, search, duplicate finder, and CLI.
-   Run test using `bundle exec rspec`

