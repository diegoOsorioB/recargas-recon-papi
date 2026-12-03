
%dw 2.0
import * from dwl::common

fun generarArchivoVirgin(payload: Object): Object =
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
            "\"folio\",\"msisdn\",\"importe\",\"fecha_hora\",\"codigo_estatus\",\"autorizacion\",\"sku\""

        var detalle = validas map (t) ->
            do {
                var codigo =
                    if (t.estatus == "EXITOSA") "00"
                    else if (t.estatus == "FALLIDA") "01"
                    else "02"

                var autorizacion =
                    if (t.estatus == "FALLIDA")
                        ""
                    else
                        (t.autorizacion default "")
                ---
                campoComillas(t.idTransaccion) ++ "," ++
                campoComillas(t.msisdn) ++ "," ++
                monto2(t.monto as Number) ++ "," ++
                campoComillas(
                    fmtIsoLocal(t.fechaHora as DateTime)
                ) ++ "," ++
                campoComillas(codigo) ++ "," ++
                campoComillas(autorizacion) ++ "," ++
                campoComillas(t.sku)
            }

        var exitosas =
            validas filter (t) -> t.estatus == "EXITOSA"

        var sumaExitosas =
            sum(exitosas map (t) -> t.monto as Number) default 0
            
        var footer =
				    "\"TOTAL\"," ++
				    (sizeOf(validas) as String) ++ "," ++
				    monto2(sumaExitosas)
        ---
        {
            header: header,
            detalle: joinBy(detalle, "\r\n"),
            footer:footer,
            escritos: sizeOf(validas),
            rechazados: sizeOf(rechazadas),
            importeTotal: sumaExitosas,
            registrosRechazados: rechazadas map (t) ->
                t ++ { motivo: "MSISDN_INVALIDO" }
        }
    }

fun generarFooterVirgin(resumen: Object): String =
    "\"TOTAL\"," ++
    (resumen.cantidad as String) ++ "," ++
    monto2(resumen.importe as Number)