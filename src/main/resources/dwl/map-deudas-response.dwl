%dw 2.0
output application/json skipNullOn="everywhere"
---
// test-acl GET /{documentNumber}/debts -> contrato PRC {meta, data.deudas[], _pagination}
// El mock devuelve items con los campos del modelo ACL; se mapean al contrato canonico.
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
		deudas: items map (item) -> {
			tipoDeuda: item.debtType,
			numeroOperacion: item.operationNumber,
			montoMoraPesos: item.arrearsAmountClp,
			montoMoraDolar: item.arrearsAmountUsd,
			diasMora: item.arrearsDays,
			fechaVencimiento: item.dueDate,
			tramoDeuda: item.arrearsRange,
			(idRetencion: item.withholdingId) if (item.withholdingId != null),
			(retencion: item.withholding) if (item.withholding != null),
			codigoProducto: item.productCode,
			idComercio: item.merchantId
		}
	},
	"_pagination": {
		page: (attributes.queryParams.page default 1) as Number,
		size: (attributes.queryParams.size default 20) as Number,
		length: sizeOf(items)
	}
}
