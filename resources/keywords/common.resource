*** Settings ***
Library     RequestsLibrary
Library    String
Variables   ../variables.py

*** Keywords ***
Create API Session
    [Documentation]    Creates the shared HTTP session (using env-driven BASE_URL)
    ...    that every test in the suite uses.
    Create Session    ${SESSION_ALIAS}    ${BASE_URL}    timeout=${REQUEST_TIMEOUT}

Delete API Session
    [Documentation]    Tears down the shared HTTP session.
    Delete All Sessions

Execute API Request
    [Documentation]    Generic keyword to execute HTTP requests dynamically against
    ...    the api_session. Normalizes the HTTP method, dispatches to the right
    ...    RequestsLibrary keyword, and centrally asserts the expected status code.
    [Arguments]    ${RequestType}    ${endpoint}    ${headers}=${NONE}    ${payload}=${NONE}
    ...    ${params}=${NONE}    ${statuscode}=200

    # Normalize method name
    ${RequestType}=    Convert To Upper Case    ${RequestType}

    IF    '${RequestType}' == 'GET'
        ${response}=    GET On Session    alias=api_session    url=${endpoint}    params=${params}  headers=${headers}    expected_status=any
    ELSE IF    '${RequestType}' == 'POST'
        ${response}=    POST On Session    alias=api_session    url=${endpoint}    json=${payload}  headers=${headers}    expected_status=any
    ELSE IF    '${RequestType}' == 'PUT'
        ${response}=    PUT On Session    alias=api_session    url=${endpoint}    json=${payload}  headers=${headers}    expected_status=any
    ELSE IF    '${RequestType}' == 'PATCH'
        ${response}=    PATCH On Session    alias=api_session    url=${endpoint}    json=${payload}  headers=${headers}    expected_status=any
    ELSE IF    '${RequestType}' == 'DELETE'
        ${response}=    DELETE On Session    alias=api_session    url=${endpoint}    headers=${headers}  expected_status=any
    ELSE
        Fail    Unsupported HTTP method: ${RequestType}
    END

    # Centralized status code assertion & error logging
    Should Be Equal As Integers    ${response.status_code}    ${statuscode}
    ...    msg=Failed! Expected status ${statuscode} but got ${response.status_code}. Body: ${response.text}
    RETURN    ${response}
