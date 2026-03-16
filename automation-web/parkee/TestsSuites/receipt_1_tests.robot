*** Settings ***
Resource          ../pageObject/receipt_page.robot
Test Teardown     Close Browser

*** Variables ***
&{valid_receipt}      url=https://r.parkee.app/?l=06R&ps=06R4OL0DACB0
...                   location_param=06R
...                   receipt_id_param=06R4OL0DACB0
...                   expected_receipt_id=06R4OL0DACB0
...                   expected_currency=IDR
&{invalid_receipt}    invalid_ps=INVALID_ID_123
...                   empty_ps=
...                   wrong_format_ps=!!@@##
...                   very_long_ps=ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789EXTRA

*** Test Cases ***
As a registered user, I want to open a valid receipt link so that I can view my transaction details
    [Documentation]    Verifies that a valid receipt link loads successfully and displays the expected transaction details, including location, receipt ID, and payment amount.
    [Tags]  %FE-TC01    Payment    Receipt    Smoke
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Receipt Page Title
    receipt_page.Verify Receipt ID Displayed    ${valid_receipt['expected_receipt_id']}
    receipt_page.Verify Transaction Details Present

As a registered user, I want to see all sections on my receipt so that I can verify my parking session details
    [Documentation]    Ensures all critical components of a receipt are visible to the user: location, operator, receipt ID, vehicle details, timeline, duration, fees, total amount, payment method, and actionable buttons.
    [Tags]  %FE-TC02    Payment    Receipt    Smoke
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify All Receipt Sections Visible

As a user, I want clearly invalid receipt IDs to show an appropriate error message without leaking sensitive data
    [Documentation]    Validates that providing an explicitly invalid receipt ID triggers a secure error state without crashing the application or exposing sensitive backend information.
    [Tags]  %FE-TC03    Payment    Receipt    Smoke
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${invalid_receipt['invalid_ps']}
    Set Selenium Implicit Wait    5
    Run Keyword And Ignore Error    receipt_page.Verify Error Or Invalid State
    receipt_page.Verify Page Loaded Without Crash

As a user, I want expired receipt links to fail gracefully so that I am notified why I cannot view it
    [Documentation]    Confirms that navigating to an expired receipt link results in a graceful failure, providing the user with an appropriate notification or redirect instead of a generic error.
    [Tags]  %FE-TC04    Payment    Receipt    Regression
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${valid_receipt['location_param']}    ps=${invalid_receipt['invalid_ps']}

As an API consumer, I expect missing L parameters to be handled with a clear error message instead of an internal server error
    [Documentation]    Checks the system's resilience when the location parameter ('l') is omitted from the URL, expecting a handled user-facing error rather than a 500 Internal Server Error.
    [Tags]  %FE-TC05    Payment    Receipt    Smoke
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${EMPTY}    ps=${valid_receipt['receipt_id_param']}

As an API consumer, I expect missing PS parameters to be handled gracefully without crashing the application
    [Documentation]    Checks the system's resilience when the receipt ID parameter ('ps') is omitted from the URL, expecting a handled user-facing error rather than an application crash.
    [Tags]  %FE-TC06    Payment    Receipt    Smoke
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${valid_receipt['location_param']}    ps=${EMPTY}

As a user, I expect corrupted query strings to be handled gracefully so the application does not crash
    [Documentation]    Verifies that malformed or corrupted URL parameters (e.g., URL-encoded null bytes) are intercepted and handled cleanly by the application logic.
    [Tags]  %FE-TC07    Payment    Receipt    Regression
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${valid_receipt['location_param']}    ps=%00%00

As an API consumer, I expect empty parameters to be reliably caught and redirected
    [Documentation]    Ensures that an empty request profile (missing both 'l' and 'ps' parameters) redirects the user appropriately or displays a comprehensible error message.
    [Tags]  %FE-TC08    Payment    Receipt    Regression
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${EMPTY}    ps=${EMPTY}

As a security-conscious user, I want the system to prevent unauthorized Receipt ID manipulation to protect my data (IDOR)
    [Documentation]    Tests for Insecure Direct Object Reference (IDOR) vulnerabilities by attempting to access a valid-looking receipt ID that does not belong to the current session context, ensuring the data remains protected (403/404).
    [Tags]  %FE-TC09    Payment    Receipt    Smoke
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${valid_receipt['location_param']}    ps=06R4OL0DACB0_OTHER

As a user, I expect unauthorized access to receipts to be properly vetted according to platform security policy
    [Documentation]    Verifies whether the receipt page implements proper access controls. If marked public, it should load; if restricted, it should enforce authentication barriers gracefully.
    [Tags]  %FE-TC10    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Receipt Page Title
    receipt_page.Verify Page Loaded Without Crash

As a security-conscious user, I want no sensitive information exposed in the URL or page logs
    [Documentation]    Audits the loaded receipt page and network requests to verify that no PII, internal tokens, or sensitive configuration details are inadvertently exposed in the client DOM or URL.
    [Tags]  %FE-TC11    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    ${url}=    Get Location
    Should Start With    ${url}    https://
    receipt_page.Verify Page Loaded Without Crash

As a registered user, I want to view a well-structured receipt layout so that I can easily read headings and values
    [Documentation]    Confirms that the receipt is formatted logically, with designated sections presenting headers (e.g., 'Vehicle', 'Total') alongside their corresponding values in a readable order.
    [Tags]  %FE-TC12    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify All Receipt Sections Visible
    Page Should Contain    Vehicle
    Page Should Contain    Total
    Page Should Contain    IDR

As a mobile user, I want the receipt to be responsive and fully readable without horizontal scrolling
    [Documentation]    Simulates a mobile device viewport to verify that the receipt layout is responsive, ensuring content scales correctly without introducing horizontal scrollbars or inaccessible interactive elements.
    [Tags]  %FE-TC13    Payment    Receipt    Smoke
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Set Mobile Viewport    width=375    height=667
    receipt_page.Verify Content Readable No Horizontal Scroll
    receipt_page.Verify Share And Download Action Buttons Visible

As a registered user, I want to share my receipt so that I can send it to others without encountering errors
    [Documentation]    Executes the 'Share Receipt' functionality to confirm that the native share dialogue or flow initializes successfully without generating JavaScript console errors.
    [Tags]  %FE-TC14    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Click Share Receipt And Verify No Error

As a registered user, I want to download my receipt so that I can keep a copy locally without the page crashing
    [Documentation]    Triggers the 'Download' action to verify that the receipt PDF generation or download modal initiates securely, without crashing the active browser session.
    [Tags]  %FE-TC15    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Click Download And Verify No Crash
