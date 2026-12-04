%dw 2.0
output application/json skipNullOn="everywhere"
---
// Body unico de error para el global-error-handler: esquema ErrorResponse del contrato PRC {meta, errors[]}.
// Cada bloque del handler solo decide httpStatus y errorMessage; este script construye el body.
{
	meta: {
		"_clienteId": vars.clienteId default null,
		"_msgId": correlationId,
		"_rqDateTime": now() as String {format: "yyyy-MM-dd'T'HH:mm:ss"},
		"_transactionId": uuid(),
		"_version": p('api.version')
	},
	errors: [{
		status: vars.httpStatus as Number,
		code: if (error.errorType.identifier == "VALIDATION") "VALIDATION_ERROR"
			else if (error.errorType.namespace == "APIKIT") "BAD_REQUEST"
			else "ORIGIN_ERROR",
		title: error.errorMessage default error.description default "Error al procesar la solicitud.",
		detalle: error.description default "",
		(source: { parameter: error.detailedDescription }) if (error.detailedDescription != null)
	}]
}
