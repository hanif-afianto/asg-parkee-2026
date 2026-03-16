# PARKEE Online Receipt – Test Automation

SDET-level test automation for the **PARKEE Online Receipt** feature: barcode-based receipt viewing at `https://r.parkee.app`.

## Project Overview

- **Feature under test**: Users scan a barcode at the parking exit, open a short URL, and view parking transaction details in the browser.
- **Scope**: Functional, UI, security, and performance checks; **review submission is not performed** in any test.
- **Stack**: Robot Framework, SeleniumLibrary.

## Installation

### Prerequisites

- Python 3.8+
- Chrome (for browser tests)
- ChromeDriver on `PATH` or compatible WebDriver

### Setup

```bash
cd parkee-online-receipt-test
python -m venv venv
source venv/bin/activate   # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

## How to Run Tests

**All tests:**

```bash
robot --outputdir reports automation-web/parkee/TestsSuites/
```

**Smoke only:**

```bash
robot --include Smoke --outputdir reports automation-web/parkee/TestsSuites/
```

**By tag:**

```bash
robot --include Receipt --outputdir reports automation-web/parkee/TestsSuites/
robot --include Regression --outputdir reports automation-web/parkee/TestsSuites/
```

**With custom output:**

```bash
robot --outputdir results --loglevel DEBUG automation-web/parkee/TestsSuites/
```

Reports: `reports/report.html`, `reports/log.html`.

## Folder Structure

```
parkee-online-receipt-test/
├── docs/
│   └── FEATURE_ANALYSIS_AND_TEST_SCENARIOS.md   # Feature analysis, 30 test scenarios, strategy
├── automation-web/
│   └── parkee/
│       ├── TestsSuites/                         # Robot test suites splitting 30+ test cases
│       ├── pageObject/                          # Page locators and UI actions
│       ├── resources/                           # Reusable config, browsers, timeouts
│       └── PythonLibrary.py                     # Custom Python functionality
├── reports/                                     # Generated reports (git-ignored)
├── requirements.txt
└── README.md
```

## Test Cases Included

| Test | Description |
|------|-------------|
| **TC-01** | Open valid receipt and verify transaction details (title, receipt ID, amount, vehicle, etc.). |
| **TC-02** | Open invalid receipt and verify page does not crash; optional error message. |
| **TC-03** | Verify receipt page loads within acceptable time (configurable threshold). |

Full scenario list (20–30 cases) and priorities are in `docs/FEATURE_ANALYSIS_AND_TEST_SCENARIOS.md`.

## Configuration

- **All test-level variables** (like valid receipt URLs, locators, and performance thresholds) are directly stored in the `*** Variables ***` sections within the test suite and page object files.
- **Environment variables**: Configured through `.env` to define base domains (e.g. `STAGING_URL_RECEPIENT_WEB`) dynamically handled in `recources.robot`.
- **Timeouts**: Page and Element wait timeouts are located alongside browser instances inside `resources/recources.robot`.

## Best Practices in This Project

- **Page Object Pattern**: Locators and domain operations are centralized in `pageObject/receipt_page.robot`. Core browser interactions are inside `resources/recources.robot`.
- **Explicit waits**: Used in keywords instead of fixed `Sleep` to reduce flakiness.
- **Tags**: Use tags such as `--include Smoke` or `--include Regression` for targeted test runs.
- **CI**: Run `robot --outputdir reports automation-web/parkee/TestsSuites/` in a job; publish `report.html` and `log.html`.

## CI/CD Example (GitHub Actions)

```yaml
- name: Run Robot tests
  run: |
    pip install -r requirements.txt
    robot --outputdir reports automation-web/parkee/TestsSuites/
- name: Upload reports
  uses: actions/upload-artifact@v4
  with:
    name: robot-reports
    path: reports/
```

## License

For use in connection with the PARKEE SDET Cloud technical test.
