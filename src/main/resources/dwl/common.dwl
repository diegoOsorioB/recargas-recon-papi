
%dw 2.0
import * from dw::core::Arrays
import * from dw::core::Strings
import * from dw::core::Numbers

fun escapar(v: Any): String =
    do {
        var s = (v default "") as String
        var necesitaComillas =
            (s contains ",") or
            (s contains '"') or
            (s contains "\n") or
            (s contains "\r")
        ---
        if (necesitaComillas)
            '"' ++ (s replace '"' with '""') ++ '"'
        else
            s
    }


fun campoComillas(v: Any): String =
    "\"" ++
    (
        if (v == null)
            ""
        else
            ((v as String) replace "\"" with "\"\"")
    ) ++ "\""

fun monto2(v: Number): String =
    v as String {format: "0.00"}


fun centavos(v: Number): String =
    round(v * 100) as String {format: "0"}


fun montoSigno(v: Number): String =
    monto2(v)

fun msisdnValido(m: String): Boolean =
    m != null and (m matches /^\d{10}$/)


fun fmtYyyyMMdd(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "yyyyMMdd"
    }

fun fmtHHmmss(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "HHmmss"
    }

fun fmtHHmmssColon(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "HH:mm:ss"
    }

fun fmtDdMMyyyy(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "ddMMyyyy"
    }

fun fmtDdMMyyyyHms(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "dd/MM/yyyy HH:mm:ss"
    }

fun fmtIsoLocal(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "yyyy-MM-dd'T'HH:mm:ssXXX"
    }

fun fmtIsoUtc(dt: DateTime): String =
    (dt >> "UTC") as String {
        format: "yyyy-MM-dd'T'HH:mm:ss'Z'"
    }


fun fmtFechaLocal(dt: DateTime): String =
    (dt >> "America/Mexico_City") as String {
        format: "yyyy-MM-dd"
    }


fun filtrarEstatus(txs: Array, incluidos: Any): Array =
    do {
        var listaEstatus =
            if (incluidos is Array)
                incluidos
            else if (incluidos is String)
                incluidos splitBy ","
            else
                []
        ---
        txs filter (t) ->
            (listaEstatus map ((e) -> trim(e as String)))
                contains (t.estatus as String)
    }

