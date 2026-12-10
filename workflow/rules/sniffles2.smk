rule sniffles2:
    input:
        bam = rules.longcalld.output.bam,
        bai = rules.longcalld.output.bam + ".bai",
        ref = lambda wc: config.get("REFS").get(config.get('ANALYSES').get(wc.analysis).get("ref")),
        fai = lambda wc: config.get("REFS").get(config.get('ANALYSES').get(wc.analysis).get("ref")) + '.fai',
        tandem = lambda wc: config.get("TANDEM").get(config.get('ANALYSES').get(wc.analysis).get("ref"),[]),
    output:
        vcf = "results/sniffles2/{analysis}.sniffles2.vcf",
    resources:
        runtime=60,
        mem_mb=32000,
        cpus_per_task=32
    threads: 32
    params:
        args = lambda wc: config.get("ANALYSES").get(wc.analysis).get("snf2_args",""),
        tandem = lambda wc, input: "--tandem-repeats {s} ".format(s=input.tandem) if input.tandem != [] else "",
    log:
        "results/logs/sniffles2/{analysis}.log"
    shell:
        """
        sniffles --input {input.bam} \
            --phase \
            --reference {input.ref} \
            --output-rnames \
            -t {threads} \
            --vcf {output.vcf} {params.args} {params.tandem}&> {log}
        """