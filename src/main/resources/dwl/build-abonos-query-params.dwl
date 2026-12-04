%dw 2.0
output application/java
---
// Query params para test-acl GET /{documentNumber}/payouts y /payouts/totals
// Contrato PRC (camelCase) -> contrato test-acl (camelCase ACL)
// Requeridos por el mock: startDate, endDate (max 31 dias), accounts, paymentMethods (C,D,P)
{
	startDate: attributes.queryParams['fecha-inicio'],
	endDate: attributes.queryParams['fecha-fin'],
	accounts: attributes.queryParams['cuenta-corriente'],
	paymentMethods: attributes.queryParams['medio-pago']
}
