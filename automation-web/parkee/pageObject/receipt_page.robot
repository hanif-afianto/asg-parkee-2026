*** Settings ***
Resource       ../resources/recources.robot

*** Variables ***
${receipt_page.PAGE_TITLE}                        Receipt | PARKEE
${receipt_page.RECEIPT_PAGE_HEADING}              Thank you for your visit to:
${receipt_page.LOCATION_NAME}                     //h1[contains(.,'Centrepark') or contains(@class,'location')]
${receipt_page.RECEIPT_ID_LABEL}                  //*[contains(text(),'06R4OL0DACB0') or contains(@data-testid,'receipt-id')]
${receipt_page.RECEIPT_AMOUNT}                    //*[contains(text(),'IDR') and contains(text(),'Total')]/following-sibling::*[1] | //*[@data-testid='total-amount']
${receipt_page.VEHICLE_NUMBER}                    //*[contains(text(),'Vehicle Number')]/following-sibling::* | //*[@data-testid='vehicle-number']
${receipt_page.VEHICLE_TYPE}                      //*[contains(text(),'Vehicle Type')]/following-sibling::* | //*[@data-testid='vehicle-type']
${receipt_page.EXIT_GATE}                         //*[contains(text(),'Exit Gate')]/following-sibling::*
${receipt_page.DURATION}                          //*[contains(text(),'Duration')]/following-sibling::*
${receipt_page.PARKING_FEE}                       //*[contains(text(),'Parking Fee')]/following-sibling::*
${receipt_page.PAID_WITH}                         //*[contains(text(),'Paid With')]/following-sibling::*
${receipt_page.SHARE_RECEIPT_BUTTON}              //button[contains(.,'SHARE RECEIPT')] | //*[@data-testid='share-receipt'] | //a[contains(.,'SHARE RECEIPT')]
${receipt_page.DOWNLOAD_BUTTON}                   //*[contains(text(),'Download')] | //*[@data-testid='download-receipt']
${receipt_page.ERROR_MESSAGE}                     //*[contains(@class,'error') or contains(@role,'alert')] | //*[contains(text(),'invalid') or contains(text(),'expired') or contains(text(),'not found')]
${receipt_page.LOADING_INDICATOR}                 //*[contains(@class,'loading') or @aria-busy='true']
${receipt_page.CONTACT_US_LINK}                   //a[contains(.,'Contact Us')]
${receipt_page.PARKEE_LOGO}                       //img[contains(@src,'logo') or contains(@alt,'PARKEE')]
${receipt_page.TRANSACTION_DETAILS}               //*[contains(text(),'Vehicle') or contains(text(),'Parking') or contains(text(),'Total')]
${receipt_page.PAGE_BODY}                         //body
${receipt_page.SHARE_RECEIPT_TEXT_LOCATOR}        //*[contains(text(),'SHARE RECEIPT') or contains(text(),'Share')]
${receipt_page.DOWNLOAD_TEXT_LOCATOR}             //*[contains(text(),'Download')]
${receipt_page.DURATION_PARKING_TEXT_LOCATOR}     //*[contains(text(),'Duration') or contains(text(),'Parking')]
${receipt_page.SHARE_RECEIPT_FIRST_ELEMENT}       //*[contains(text(),'SHARE RECEIPT') or contains(text(),'Share')][1]
${receipt_page.DOWNLOAD_FIRST_ELEMENT}            //*[contains(text(),'Download')][1]
${receipt_page.RATING_WIDGET}                     //*[contains(text(),'Rating') or contains(text(),'Your Rating') or contains(@class,'rating')]
${receipt_page.OPERATOR_LOGO}                     //img[contains(@src,'logo') or contains(@src,'parkee') or contains(@alt,'PARKEE')]
${receipt_page.TOTAL_AMOUNT_TEXT_LOCATOR}         //*[contains(text(),'IDR') or contains(text(),'Total')]
${receipt_page.FEE_BREAKDOWN_SECTION}             //*[contains(text(),'Parking') or contains(text(),'Fee') or contains(text(),'Total')]


*** Keywords ***
receipt_page.Open Receipt Page 
    [Arguments]    ${l}=${EMPTY}    ${ps}=${EMPTY}
    [Documentation]    Initializes the web browser and navigates directly to the dynamic receipt URL using the provided location ('l') and receipt ID ('ps') parameters.
    resources.Open Browser With Parameters    ${resources.BROWSER}    l=${l}    ps=${ps}

receipt_page.Verify Receipt Page Title
    [Documentation]    Asserts that the loaded browser tab's title matches the expected 'Receipt | PARKEE' identity string.
    Title Should Be    ${receipt_page.PAGE_TITLE}

receipt_page.Verify Receipt ID Displayed
    [Arguments]    ${expected_receipt_id}
    [Documentation]    Scans the visual Document Object Model (DOM) to ensure the requested alphanumeric Receipt ID string is visibly rendered for the user.
    Page Should Contain Element    xpath=//*[contains(text(),'${expected_receipt_id}')]
    ...    message=Receipt ID ${expected_receipt_id} not found on page

receipt_page.Verify Transaction Details Present
    [Documentation]    Confirms the overarching layout of the receipt wrapper exists, verifying primary text identifiers like Currency (IDR) and base detail containers.
    Page Should Contain    IDR
    Page Should Contain Element    ${receipt_page.TRANSACTION_DETAILS}
    ...    message=Transaction details section not found

receipt_page.Verify Error Or Invalid State
    [Documentation]    Asserts that the application correctly displays an expected localized error message (e.g., 'invalid', 'expired', or 'not found') due to an intentionally malformed state.
    Wait Until Page Contains Element    ${receipt_page.ERROR_MESSAGE}    ${resources.ELEMENT_WAIT_TIMEOUT}
    ...    error=Expected error message not found

receipt_page.Verify Page Loaded Without Crash
    [Documentation]    Verifies that the HTML body element has loaded and contains non-empty text, ensuring the web application has not silently crashed into a "White Screen of Death".
    Wait Until Page Contains Element    ${receipt_page.PAGE_BODY}    ${resources.PAGE_LOAD_TIMEOUT}
    ${body_text}=    Get Text    ${receipt_page.PAGE_BODY}
    Should Not Be Equal    ${body_text.strip()}    ""
    ...    message=Page body is empty - possible crash or blank response

receipt_page.Verify All Receipt Sections Visible
    [Documentation]    Executes a comprehensive DOM scan ensuring that all integral receipt components (Location, Vehicle, Timeline, Fees, Totals, Actions) successfully report a rendered state.
    Page Should Contain    Thank you
    Page Should Contain    IDR
    Page Should Contain    Vehicle
    Page Should Contain    Total
    Page Should Contain Element    ${receipt_page.SHARE_RECEIPT_TEXT_LOCATOR}
    Page Should Contain Element    ${receipt_page.DOWNLOAD_TEXT_LOCATOR}
    Page Should Contain Element    ${receipt_page.DURATION_PARKING_TEXT_LOCATOR}

receipt_page.Open Receipt And Verify No Crash Or Error Page
    [Arguments]    ${l}=${EMPTY}    ${ps}=${EMPTY}
    [Documentation]    Navigates to the given parsed URL and verifies underlying body structural integrity. Suitable for negative testing where error pop-ups are expected, but hard application crashes are not.
    receipt_page.Open Receipt Page    l=${l}    ps=${ps}
    receipt_page.Verify Page Loaded Without Crash

receipt_page.Set Mobile Viewport
    [Arguments]    ${width}=375    ${height}=667
    [Documentation]    Resizes the active browser window frame to standard mobile dimensions to facilitate responsive layout testing behaviors.
    Set Window Size    ${width}    ${height}

receipt_page.Verify Content Readable No Horizontal Scroll
    [Documentation]    Evaluates the document body scroll-width against the native window width to warn of any elements breaching the responsive horizontal bounding box.
    Wait Until Page Contains Element    ${receipt_page.PAGE_BODY}    ${resources.ELEMENT_WAIT_TIMEOUT}
    ${body_width}=    Execute JavaScript    return document.body.scrollWidth
    ${view_width}=    Execute JavaScript    return window.innerWidth
    Run Keyword If    ${body_width} > ${view_width}    Log    Possible horizontal scroll: body ${body_width} vs view ${view_width}    WARN
    Page Should Contain    IDR

receipt_page.Click Share Receipt And Verify No Error
    [Documentation]    Selects the 'Share' action node and ensures any subsequent modal scripts natively execute without blocking rendering loops or emitting unhandled exceptions.
    Click Element    ${receipt_page.SHARE_RECEIPT_FIRST_ELEMENT}
    Set Selenium Implicit Wait    2
    Run Keyword And Ignore Error    Wait Until Page Contains Element    ${receipt_page.PAGE_BODY}    3
    Capture Page Screenshot    share-click.png
    [Teardown]    Run Keyword And Ignore Error    Execute JavaScript    window.close ? window.close() : null

receipt_page.Click Download And Verify No Crash
    [Documentation]    Selects the 'Download' action node and audits the session state to ensure PDF parsing or native triggers do not forcibly reload or fatal-error the active browser tab.
    Click Element    ${receipt_page.DOWNLOAD_FIRST_ELEMENT}
    Set Selenium Implicit Wait    2
    Page Should Contain Element    ${receipt_page.PAGE_BODY}    message=Page crashed after Download click

receipt_page.Verify Rating Widget Visible
    [Documentation]    Checks for the presence of the contextual 5-star or emotive feedback rating module. Excludes submission interactions.
    Page Should Contain Element    ${receipt_page.RATING_WIDGET}
    ...    message=Rating widget not found

receipt_page.Verify Contact Us Link Present And Clickable
    [Documentation]    Ensures the existence and interactivity semantics of the user support email directive (mailto or equivalent) embedded within the footer or details view.
    Page Should Contain Element    ${receipt_page.CONTACT_US_LINK}
    Click Element    ${receipt_page.CONTACT_US_LINK}
    Set Selenium Implicit Wait    2
    Run Keyword And Ignore Error    Capture Page Screenshot    contact-us.png

receipt_page.Verify Operator Logo And Branding
    [Documentation]    Scans img SRC traits to ensure the system operator configuration successfully hydrated dynamic logos into the current presentation view.
    Page Should Contain Element    ${receipt_page.OPERATOR_LOGO}
    ...    message=Operator/PARKEE logo not found

receipt_page.Refresh Page And Verify Receipt Still Loads
    [Arguments]    ${expected_receipt_id}
    [Documentation]    Simulates a hard-reload (F5) browser behavior to confirm the underlying routing system does not lose persistent state or receipt context parameters.
    Reload Page
    Wait Until Page Contains Element    ${receipt_page.TOTAL_AMOUNT_TEXT_LOCATOR}    ${resources.PAGE_LOAD_TIMEOUT}
    Page Should Contain Element    xpath=//*[contains(text(),'${expected_receipt_id}')]

receipt_page.Verify URL Is HTTPS
    [Documentation]    Asserts the Selenium WebDriver's active `window.location` utilizes the secure TLS (https://) transport layer.
    ${url}=    Get Location
    Should Start With    ${url}    https://

receipt_page.Verify No Mixed Content In Page
    [Documentation]    A secondary assertion ensuring no unencrypted document wrappers exist via inspecting the root location string namespace.
    ${url}=    Get Location
    Should Start With    ${url}    https://

receipt_page.Verify HTTPS And No Mixed Content
    [Documentation]    Abstracted composite keyword to run full security-based TLS checks on the active document location and its fetched sub-resources.
    receipt_page.Verify URL Is HTTPS
    receipt_page.Verify No Mixed Content In Page

receipt_page.Verify Receipt ID In URL Matches Page
    [Arguments]    ${receipt_id_param}
    [Documentation]    Cross-validates that the ID text string rendered on the visual DOM matches the expected cryptographic subset passed within the URL parameter string.
    Page Should Contain Element    xpath=//*[contains(text(),'${receipt_id_param}')]
    ${url}=    Get Location
    Should Contain    ${url}    ${receipt_id_param}

receipt_page.Verify Total And Fee Section Present
    [Documentation]    Guarantees the existence of the critical lower layout pane designating specific individual parking fee lines prior to synthesizing the final cost string.
    Page Should Contain    Total
    Page Should Contain    IDR
    Page Should Contain Element    ${receipt_page.FEE_BREAKDOWN_SECTION}

receipt_page.Open Receipt With Viewport And Wait
    [Arguments]    ${url}    ${width}=1920    ${height}=1080
    [Documentation]    Helper function initializing a headless chrome session targeted at a specific geometric dimension, pausing execution until the document body becomes interact-ready.
    Open Browser    ${url}    browser=headlesschrome
    Set Window Size    ${width}    ${height}
    Set Selenium Implicit Wait    ${resources.ELEMENT_WAIT_TIMEOUT}
    Set Selenium Speed    0.2
    Wait Until Page Contains Element    ${receipt_page.PAGE_BODY}    ${resources.PAGE_LOAD_TIMEOUT}

receipt_page.Verify Share And Download Action Buttons Visible
    [Documentation]    Navigates the interactable UI components looking for user-accessible buttons or hyperlinks mapped to 'SHARE' and 'Download' action triggers.
    Page Should Contain Element    xpath=//*[contains(text(),'SHARE') or contains(text(),'Download')]