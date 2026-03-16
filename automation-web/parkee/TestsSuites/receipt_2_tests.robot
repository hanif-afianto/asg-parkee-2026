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
As a user, I expect special characters in URL parameters to be neutralized safely to prevent crashes
    [Documentation]    Injects prohibited special characters into the URL query parameters to ensure they are sanitized or rejected safely, maintaining system stability.
    [Tags]  %FE-TC22    Payment    Receipt    Regression
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${valid_receipt['location_param']}    ps=${invalid_receipt['wrong_format_ps']}

As a system, I expect overly long receipt IDs to be truncated or rejected securely to prevent overflows
    [Documentation]    Submits extremely long string values within the receipt ID parameter to test for buffer overflows or display truncation issues, confirming the system handles extreme lengths robustly.
    [Tags]  %FE-TC23    Payment    Receipt    Regression
    receipt_page.Open Receipt And Verify No Crash Or Error Page    l=${valid_receipt['location_param']}    ps=${invalid_receipt['very_long_ps']}

As a security-conscious user, I want my receipt to securely load over HTTPS so that my transaction data is protected
    [Documentation]    Ensures the application enforces HTTPS transmission across the root domain and all imported visual/functional resources (blocking mixed-content).
    [Tags]  %FE-TC24    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify HTTPS And No Mixed Content

As a registered user, I want to see a rating widget on my receipt so that I can optionally provide feedback
    [Documentation]    Checks that the user feedback module (Rating Widget) successfully renders on the receipt interface. This test deliberately stops short of submitting a live review to avoid polluting production metrics.
    [Tags]  %FE-TC25    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Rating Widget Visible

As a registered user, I want to access a Contact Us link so that I can reach support if needed
    [Documentation]    Verifies the existence and functionality of the 'Contact Us' hyper-link, ensuring users have a visible pathway to customer support.
    [Tags]  %FE-TC26    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Contact Us Link Present And Clickable

As a registered user, I want to see the operator logo and branding on my receipt so that I can verify authenticity
    [Documentation]    Validates that the correct parking operator logo and PARKEE system branding are fetched and rendered properly upon receipt initialization.
    [Tags]  %FE-TC27    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Operator Logo And Branding

As a registered user, I want my receipt ID to be clearly displayed so that I can verify it matches my requested transaction
    [Documentation]    Cross-references the receipt ID displayed in the visual UI with the cryptographic 'ps' parameter supplied in the active URL to verify data consistency.
    [Tags]  %FE-TC28    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Receipt ID In URL Matches Page    ${valid_receipt['expected_receipt_id']}

As a registered user, I want to see a consistent fee breakdown sum so that I can understand my parking charges
    [Documentation]    Ensures the existence of a distinct breakdown of transaction charges, allowing the user to view the Base Parking Fee, Service Fees, and final Total accurately.
    [Tags]  %FE-TC29    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Verify Total And Fee Section Present

As a registered user, I want the receipt to still load properly after refreshing the page so that I do not lose my context
    [Documentation]    Performs a hard page refresh after initial receipt load to confirm that the session architecture persists the receipt data cleanly without routing loops or expired token errors.
    [Tags]  %FE-TC30    Payment    Receipt    Regression
    receipt_page.Open Receipt Page    l=${valid_receipt['location_param']}    ps=${valid_receipt['receipt_id_param']}
    receipt_page.Refresh Page And Verify Receipt Still Loads    ${valid_receipt['expected_receipt_id']}
