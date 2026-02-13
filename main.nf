#!/usr/bin/env nextflow
/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    winklerin/contig_catalogue
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    Github : https://github.com/winklerin/contig_catalogue
----------------------------------------------------------------------------------------
*/

nextflow.enable.dsl = 2


//
// MODULE: Installed directly from nf-core/modules
//

include { MMSEQS_FASTA_CLUSTER } from './subworkflows/nf-core/mmseqs_fasta_cluster/main'
include { RENAME_FASTA_HEADERS } from './modules/local/rename_fasta_headers'
include { CONCAT_FASTAS }        from './modules/local/concat_fastas'

//
// WORKFLOW: Run main winklerin/contig_catalogue analysis pipeline
//
workflow CONTIG_CATALOGUE {

    Channel
        .fromSamplesheet('input')
        .map { meta, row ->
        tuple(meta, file(row.assembly))
    }
        .set { ch_input }

    ch_renamed = RENAME_FASTA_HEADERS(ch_assemblies)

    ch_pan_fasta = CONCAT_FASTAS(
        ch_renamed
            .map { meta, fasta -> fasta }
            .collect()
    )

    ch_mmseqs_input = ch_pan_fasta.map { fasta ->
        tuple([ id: "panassembly" ], fasta)
    }

    MMSEQS_FASTA_CLUSTER(
        ch_mmseqs_input,
        params.min_seq_id,
        params.cov_mode,
        params.cluster_mode
    )
}

