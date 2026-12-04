%dw 2.0
output application/json skipNullOn="everywhere"
---
// Traduce un error 4xx de contrato del backend test-acl (400/404/422) al ErrorResponse de la PRC {meta, errors[]}.
// El backend devuelve errors[] (code/status/title/detail); el contrato PRC usa "detalle".
// NUNCA se reintenta: se traduce tal cual preservando el codigo HTTP.
{
	meta: {
		"_clienteId": vars.clienteId default null,
		"_msgId": correlationId,
		"_rqDateTime": now() as String {format: "yyyy-MM-dd'T'HH:mm:ss"},
		"_transactionId": uuid(),
		"_version": p('api.version')
	},
	errors: if (isEmpty(payload.errors default []))
		[{
			status: vars.aclStatus as Number,
			code: "BAD_REQUEST",
			title: "Solicitud invalida.",
			detalle: "El sistema de origen rechazo la solicitud sin detalle."
		}]
	else
		payload.errors map (e) -> {
			status: (e.status default vars.aclStatus) as Number,
			code: e.code default "BAD_REQUEST",
			title: e.title default "Solicitud invalida.",
			detalle: e.detail default "",
			(source: { parameter: e.source.parameter }) if ((e.source default {}) .parameter != null)
		}
}
