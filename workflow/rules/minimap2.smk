rule minimap2:
    input:
        fqs = lambda wc: config.get("READSETS").get(config.get('ANALYSES').get(wc.analysis).get("readset")),
        ref = lambda wc: config.get("REFS").get(config.get('ANALYSES').get(wc.analysis).get("ref")),
    output:
        sam = temp("results/minimap2/{analysis}.sam"),
        bam = "results/minimap2/{analysis}.bam",
        bai = "results/minimap2/{analysis}.bam.bai"
    params:
        args = lambda wc: config.get("ANALYSES").get(wc.analysis).get("mm2_args","")
    resources:
        mem_mb=32000,
        runtime=120,
        cpus_per_task=24,
    threads: 24
    shell:
        """
        minimap2 -t {threads} -a {params.args} {input.ref} {input.fqs} > {output.sam}
        samtools sort -@ {threads} -o {output.bam} {output.sam}
        samtools index {output.bam}
        """