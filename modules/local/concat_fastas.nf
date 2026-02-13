process CONCAT_FASTAS {

    tag "pan-assembly"

    input:
    path fastas

    output:
    path "all_contigs.fasta"

    script:
    """
    cat ${fastas.join(' ')} > all_contigs.fasta
    """
}
