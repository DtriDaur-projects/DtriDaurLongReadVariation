
## Initial Setup

```
pixi init
pixi project channel add conda-forge
pixi project channel add bioconda
pixi config set --local run-post-link-scripts insecure
pixi add snakemake snakemake-executor-plugin-slurm
<additional installation>
```


## Run on new amarel

```
snakemake --executor slurm --default-resources slurm_partition=main --retries 1 --latency-wait 22 --jobs 100 -kpn
```