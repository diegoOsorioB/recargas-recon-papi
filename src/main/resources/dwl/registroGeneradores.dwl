%dw 2.0

import * from dwl::altan
import * from dwl::diri
import * from dwl::virgin
import * from dwl::att
import * from dwl::mtcenter

var generadores = {
    ALTAN: generarArchivoAltan,
    DIRI: generarArchivoDiri,
    VIRGIN: generarArchivoVirgin,
    ATT: generarArchivoATT,
    MTCENTER: generarArchivoMTCenter
}

var generadoresFooter = {
    ALTAN: generarFooterAltan,
    DIRI: generarFooterDiri,
    VIRGIN: generarFooterVirgin,
    ATT: generarFooterATT,
    MTCENTER: generarFooterMTCenter
}

fun obtenerGenerador(proveedor) =
    generadores[upper(proveedor as String)]
    
fun obtenerGeneradorFooter(proveedor) =
    generadoresFooter[upper(proveedor as String)]