# Client Search Tool


Ruby CLI tool to search clients by name and  identify duplicate emails.

## Setup and Usage
    rbenv install # will install ruby version from.ruby-version
    bundle install
    chmod +x bin/client_search
    bin/client_search search "john"
    bin/client_search duplicates

## Assumptions and Decisions Made

-   Search is case-insensitive.
-   Only `full_name` is searchable.
-   Input JSON must be valid.
-   Default dataset is `data/clients.json`.

## Known Limitations & Future Improvements

-   No dynamic field search yet.
-   No support for custom JSON file inputs.
-   REST API layer could be added in future.
-   Large file streaming not implemented.

## Automated Tests

-   Includes tests for edge cases.
-   Includes negative (failure) scenarios.
-   Covers: loader, search, duplicate finder, and CLI.
-   Run test using `bundle exec rspec`

