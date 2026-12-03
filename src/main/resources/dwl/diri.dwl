
%dw 2.0
import * from dwl::common

fun generarArchivoDiri(payload: Object): Object =
    do {
        var transacciones = payload.transacciones default []
        var fechaConciliada = payload.fechaConciliada
        var partesFecha = fechaConciliada splitBy "-"
        var fechaDiri =
            partesFecha[2] ++ partesFecha[1] ++ partesFecha[0]

        var incluidos = filtrarEstatus(
            transacciones,
            payload.estatusIncluidos
        )

        var validas = incluidos filter (t) ->
            msisdnValido(t.msisdn)

        var rechazadas = incluidos filter (t) ->
            not msisdnValido(t.msisdn)

        var header =
            joinBy(["01", "DIRI", fechaDiri], ",")

        var detalle = validas map (t) ->
            do {
                var tipo =
                    if (t.estatus == "REVERSADA") "R"
                    else "E"

                var columnas = [
                    "02",
                    escapar(t.idTransaccion),
                    escapar(t.msisdn),
                    centavos(t.monto as Number),
                    escapar(
                        fmtDdMMyyyyHms(t.fechaHora as DateTime)
                    ),
                    escapar(t.autorizacion),
                    tipo
                ]
                ---
                joinBy(columnas, ",")
            }

        var sumaNeta =
            sum(
                validas map (t) ->
                    if (t.estatus == "REVERSADA")
                        -(t.monto as Number) * 100
                    else
                        (t.monto as Number) * 100
            ) default 0

        var totalCentavos = round(sumaNeta)
        
       var footer =
			    "99," ++
			    (sizeOf(validas) as String) ++ "," ++
			    (totalCentavos as String)
        ---
        {
            header: header,
            detalle: joinBy(detalle, "\n"),
            footer:footer,
            escritos: sizeOf(validas),
            rechazados: sizeOf(rechazadas),
            importeTotal: totalCentavos / 100,
            registrosRechazados: rechazadas map (t) ->
                t ++ { motivo: "MSISDN_INVALIDO" }
        }
    }
    
fun generarFooterDiri(resumen: Object): String =
    "99," ++
    (resumen.cantidad as String) ++ "," ++
    (round((resumen.importe as Number) * 100) as String)
