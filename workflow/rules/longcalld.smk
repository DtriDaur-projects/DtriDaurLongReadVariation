rule longcalld:
    input:
        ref = lambda wc: config.get("REFS").get(config.get('ANALYSES').get(wc.analysis).get("ref")),
        fai = lambda wc: config.get("REFS").get(config.get('ANALYSES').get(wc.analysis).get("ref")) + '.fai',
        tes = lambda wc: config.get("TES").get(config.get('ANALYSES').get(wc.analysis).get("ref"),[]),
        bam = rules.minimap2.output.bam,
        bai = rules.minimap2.output.bai,
    output:
        vcf = "results/longcalld/{analysis}.vcf.gz",
        unsortbam = temp("results/longcalld/{analysis}.refined.tmp.bam"),
        bam = "results/longcalld/{analysis}.refined.bam",
        bai = "results/longcalld/{analysis}.refined.bam.bai",
    resources:
        mem_mb=96000,
        runtime=320,
        cpus_per_task=12,
    threads: 12
    params:
        tes = lambda wc, input: "-T {s} ".format(s=input.tes) if input.tes != [] else "",
        args = lambda wc: config.get("ANALYSES").get(wc.analysis).get("lcd_args",""),
        sample_name = "{analysis}"
    log:
        "results/logs/longcalld/{analysis}.log"
    shell:
        """
        longcallD call {input.ref} {input.bam} {params.args} \
            --refine-aln -b {output.unsortbam} \
            --out-var-rnames \
            -n {params.sample_name} \
            --mosaic \
            --all-ctg \
            -O z \
            -t {threads} {params.tes}> {output.vcf} 2> {log}
        samtools sort -@ {threads} -o {output.bam} {output.unsortbam}
        samtools index {output.bam}
        """