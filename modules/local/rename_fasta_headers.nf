process RENAME_FASTA_HEADERS {

    tag "${meta.id}"

    input:
    tuple val(meta), path(fasta)

    output:
    tuple val(meta), path("${meta.id}.renamed.fasta")

    script:
    """
    zcat ${fasta} | \
    awk -v sample="${meta.id}" '
        /^>/ {
            sub(/^>/, "")
            print ">"sample"|" \$0
            next
        }
        { print }
    ' > ${meta.id}.renamed.fasta
    """
}
