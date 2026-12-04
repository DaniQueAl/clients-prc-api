%dw 2.0
output application/json skipNullOn="everywhere"
---
// EXAMPLE: map the backend response to the API contract
{
    id: payload.Id default vars.resourceId,
    name: payload.Name
}
