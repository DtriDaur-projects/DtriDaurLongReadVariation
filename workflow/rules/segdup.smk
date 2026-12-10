# find 'possible' segdups

rule mosdepth:
    input:
        bam = rules.longcalld.output.bam,
        bai = rules.longcalld.output.bam + ".bai",
    output:
        global_dist = "results/mosdepth/{analysis}.mosdepth.global.dist.txt",
        summary = "results/mosdepth/{analysis}.mosdepth.summary.txt",
        bed = "results/mosdepth/{analysis}.regions.bed.gz",
        csi = "results/mosdepth/{analysis}.regions.bed.gz.csi",
    params:
        pfx = "results/mosdepth/{analysis}",# $(dirname {output.bed})/$(basename {output.bed} .quantized.bed)
    log:
        "results/logs/mosdepth/{analysis}.log"
    resources:
        runtime=20,
        mem_mb=24000,
        cpus_per_task=16
    shell:
        """
        mosdepth -t {threads} -b 1000 -n --fast-mode {params.pfx} {input.bam} 2> {log}
        """

rule call_possible_collapsed_segdups:
    input:
        bed = rules.mosdepth.output.bed,
        csi = rules.mosdepth.output.csi,
    output:
        bed = "results/possible_collapses_segdups/{analysis}.possible_collapses_segdups.bed",
        bw = "results/possible_collapses_segdups/{analysis}.depth_above_local_background.bw",
    resources:
        runtime=30,
        mem_mb=32000,
        cpus_per_task=1
    script:
        "../scripts/possible_collapsed_segdups.R"
