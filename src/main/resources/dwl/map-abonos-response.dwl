%dw 2.0
output application/json skipNullOn="everywhere"
---
// Consolidacion abonos (scatter-gather):
// - vars.payoutsPayload:  test-acl GET /{documentNumber}/payouts (completo) -> abonosPorDia
// - vars.totalsPayload:   test-acl GET /{documentNumber}/payouts/totals (paginado) -> abonosPorComercio
var payoutsItems = vars.payoutsPayload.items default []
var totalsItems = vars.totalsPayload.items default []
{
	meta: {
		"_clienteId": vars.clienteId,
		"_msgId": correlationId,
		"_rqDateTime": now() as String {format: "yyyy-MM-dd'T'HH:mm:ss"},
		"_transactionId": uuid(),
		"_version": p('api.version')
	},
	data: {
		abonosPorDia: payoutsItems map (item) -> {
			fecha: item.date,
			montoAbono: item.payoutAmount,
			comisionAbono: item.payoutFee,
			ivaAbono: item.payoutTax,
			montoAnulacion: item.reversalAmount,
			comisionAnulacion: item.reversalFee,
			ivaAnulacion: item.reversalTax,
			montoCobro: item.chargeAmount,
			ivaCobro: item.chargeTax,
			totalAbono: item.totalPayout
		},
		abonosPorComercio: totalsItems map (item) -> {
			codigoComercio: item.merchantId,
			nombreFantasia: item.merchantName,
			totalAbonos: item.totalPayouts
		}
	},
	"_pagination": {
		page: (attributes.queryParams.page default 1) as Number,
		size: (attributes.queryParams.size default 20) as Number,
		length: sizeOf(totalsItems)
	}
}
