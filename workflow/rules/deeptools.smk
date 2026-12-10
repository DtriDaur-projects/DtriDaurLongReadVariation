rule bamcoverage:
    input:
        bam = rules.longcalld.output.bam,
        bai = rules.longcalld.output.bam + ".bai",
    output:
        bw = "results/bigwigs/{analysis}.bw"
    threads:
        32
    resources:
        runtime=60,
        mem_mb=24000,
        cpus_per_task=32
    shell:
        """
        bamCoverage --samFlagExclude 256 --ignoreDuplicates -b {input.bam} -o {output.bw} -of bigwig -p {threads} --binSize 10000 --normalizeUsing CPM
        """
