%dw 2.0
output application/json skipNullOn="everywhere"
---
// test-acl GET /{documentNumber}/withholdings -> contrato PRC {meta, data.retenciones[], _pagination}
var items = payload.items default []
{
	meta: {
		"_clienteId": vars.clienteId,
		"_msgId": correlationId,
		"_rqDateTime": now() as String {format: "yyyy-MM-dd'T'HH:mm:ss"},
		"_transactionId": uuid(),
		"_version": p('api.version')
	},
	data: {
		retenciones: items map (item) -> {
			fechaRetencion: item.date,
			motivoRetencion: item.reason,
			montoRetencion: item.amount
		}
	},
	"_pagination": {
		page: (attributes.queryParams.page default 1) as Number,
		size: (attributes.queryParams.size default 20) as Number,
		length: sizeOf(items)
	}
}
