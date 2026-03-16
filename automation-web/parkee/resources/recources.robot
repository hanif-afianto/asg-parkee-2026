*** Settings ***
Documentation     PARKEE Online Receipt – Robot Framework tests
...               Based on Test Scenario Design (TC-01 to TC-30). Not automated: TC-16 (network failure),
...               TC-17 (backend 5xx), TC-18 (backend slow), TC-20 (high concurrent), TC-21 (XSS) – require mocks/special setup.
Library     SeleniumLibrary
Library     ../PythonLibrary.py


*** Variables ***
${resources.ENV}                          STAGING
${resources.PAGE_LOAD_TIMEOUT}            15
${resources.ELEMENT_WAIT_TIMEOUT}         10
${resources.BROWSER}                      CHROME_HEADLESS
${resources.PATH_DOWNLOAD_LOCATION}       ${EXECDIR}${/}downloads


*** Keywords ***
resources.Open Browser
    [Arguments]    ${browser}    ${website}=RECEPIENT
    [Documentation]    Instantiates a webdriver session with predefined preferences (downloads, popups disabled, maximized) tailored to the specified browser engine.
    ${prefs}=    Create Dictionary
    ...    download.default_directory=${resources.PATH_DOWNLOAD_LOCATION} 
    ...    download.prompt_for_download=False
    ...    download.directory_upgrade=True
    ...    plugins.always_open_pdf_externally=True
    ...    profile.default_content_setting_values.notifications=2
    ...    profile.default_content_settings.popups=0
    ...    profile.password_manager_enabled=${False}
    ...    profile.password_manager_leak_detection=${False}
    ...    credentials_enable_services=${False}
    ${options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    Call Method    ${options}    add_experimental_option    prefs    ${prefs}
    Call Method    ${options}    add_argument    --disable-notifications
    Call Method    ${options}    add_argument    --disable-popup-blocking
    Call Method    ${options}    add_argument    --start-maximized

    Run Keyword If    '${browser}' == 'CHROME'   resources.Setup Browser    chrome     ${options}    ${website}
    ...    ELSE IF    '${browser}' == 'CHROME_HEADLESS'   resources.Setup Browser    headlesschrome    ${options}    ${website}
    ...    ELSE IF    '${browser}' == 'CHROMIUM_HEADLESS'   resources.Open chromium     ${options}    headless    ${website}
    ...    ELSE IF    '${browser}' == 'CHROMIUM'   resources.Open chromium     ${options}    normal    ${website}
    ...    ELSE    Fail    Invalid browser: ${browser}

resources.Setup Browser
    [Documentation]    Configures and launches a standard Chrome instance, routing it to the specified environment URL while applying standard window sizing constraints.
    [Arguments]    ${browser}    ${options}=${None}    ${website}=RECEPIENT
    IF    '${website}' == 'RECEPIENT'
        ${target_url}=    Set Variable    %{${resources.ENV}_URL_RECEPIENT_WEB}
    ELSE
        Fail    Invalid website: ${website}
    END
        
    Open Browser    ${target_url}    ${browser}    options=${options}
    
    ${headless}=    Run Keyword And Return Status    Should Contain    ${browser}    headlesschrome
    IF    ${headless}
        Set Window Size    1920    1080
    ELSE
        Maximize Browser Window
    END
    Set Selenium Speed    0.1s

resources.Open chromium
    [Documentation]    Initializes a Chromium-based driver instance optimized for CI/CD environments (no-sandbox, headless fallback) with file-download capabilities enabled.
    [Arguments]    ${options}=${None}    ${mode}=normal    ${website}=RECEPIENT
    IF    '${website}' == 'RECEPIENT'
        ${target_url}=    Set Variable    %{${resources.ENV}_URL_RECEPIENT_WEB}
    ELSE
        Fail    Invalid website: ${website}
    END

    Run Keyword If    '${options}' == ${None}
    ...    ${options}=    Evaluate    sys.modules['selenium.webdriver'].chrome.options.Options()    sys, selenium.webdriver
    Run Keyword If    '${mode}' == 'headless'    Call Method    ${options}    add_argument    --headless
    Call Method    ${options}    add_argument    --disable-gpu
    Call Method    ${options}    add_argument    --no-sandbox
    Call Method    ${options}    add_argument    --disable-dev-shm-usage

    Open Browser   ${target_url}    chrome    options=${options}
    Set Window Size    1920    1080
    Set Selenium Speed    0.1s

resources.Open Browser With Parameters
    [Arguments]    ${browser}    ${l}=${EMPTY}    ${ps}=${EMPTY}    ${website}=RECEPIENT
    [Documentation]    Wraps the core browser initialization sequence, dynamically appending the Location ('l') and Receipt ID ('ps') query strings to the base destination URL before navigating.
    resources.Open Browser    ${browser}    ${website}
    IF    '${website}' == 'RECEPIENT'
        ${target_url}=    Set Variable    %{${resources.ENV}_URL_RECEPIENT_WEB}
        IF    '${l}' != '${EMPTY}' and '${ps}' != '${EMPTY}'
            ${target_url}=    Set Variable    ${target_url}?l=${l}&ps=${ps}
            Go To    ${target_url}
        END
    ELSE
        Fail    Invalid website: ${website}
    END