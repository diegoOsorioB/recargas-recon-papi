
%dw 2.0
import * from dwl::common

fun generarArchivoMTCenter(payload: Object): Object =
    do {
        var transacciones = payload.transacciones default []
        var fechaConciliada = payload.fechaConciliada

        var incluidos = filtrarEstatus(
            transacciones,
            payload.estatusIncluidos
        )

        var validas = incluidos filter (t) ->
            msisdnValido(t.msisdn)

        var rechazadas = incluidos filter (t) ->
            not msisdnValido(t.msisdn)

        var header =
            "INICIO,MTCENTER," ++ fechaConciliada

        var detalle = validas map (t) ->
            do {
                var montoFinal =
                    if (t.estatus == "REVERSADA")
                        -(t.monto as Number)
                    else
                        (t.monto as Number)
                ---
                escapar(t.puntoVenta) ++ "," ++
                escapar(t.idTransaccion) ++ "," ++
                escapar(t.msisdn) ++ "," ++
                montoSigno(montoFinal) ++ "," ++
                fmtFechaLocal(t.fechaHora as DateTime) ++ "," ++
                fmtHHmmssColon(t.fechaHora as DateTime) ++ "," ++
                escapar(t.autorizacion)
            }

        var sumaNeta =
            sum(
                validas map (t) ->
                    if (t.estatus == "REVERSADA")
                        -(t.monto as Number)
                    else
                        (t.monto as Number)
            ) default 0
            
        var footer =
				    "TOTAL," ++
				    (sizeOf(validas) as String) ++ "," ++
				    monto2(sumaNeta)
        ---
        {
            header: header,
            detalle: joinBy(detalle, "\n"),
            footer:footer,
            escritos: sizeOf(validas),
            rechazados: sizeOf(rechazadas),
            importeTotal: sumaNeta,
            registrosRechazados: rechazadas map (t) ->
                t ++ { motivo: "MSISDN_INVALIDO" }
        }
    }

    
fun generarFooterMTCenter(resumen: Object): String =
    "TOTAL," ++
    (resumen.cantidad as String) ++ "," ++
    monto2(resumen.importe as Number)