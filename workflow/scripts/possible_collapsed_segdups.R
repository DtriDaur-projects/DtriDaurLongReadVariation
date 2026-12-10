library(tidyverse)
library(plyranges)

if (exists("snakemake")) {
  bed <- snakemake@input$bed
} else {
  bed <- "results/mosdepth/daur_hifi.regions.bed.gz"
}


gr <- read_bed(bed)

sl <-gr |> as_tibble() |>
  group_by(seqnames) |>
  slice_max(end) |>
  select(seqnames,end) |>
  deframe()

seqlengths(gr) <- sl

meds <- gr |> 
  mutate(score=as.numeric(name)) |>
  group_by(seqnames) |>
  mutate(med = median(score,na.rm=T)) |>
  ungroup()

smooth <- meds |>
  group_by(seqnames) |>
  mutate(prev = lag(score),
         nex = lead(score)) |>
  ungroup() |>
  mutate(prev = if_else(is.na(prev),score,prev)) |>
  mutate(smooth = pmap_dbl(list(score,nex,prev), .f = \(x,y,z) {mean(c(x,y,z))}))

sliding_window <- seqinfo(smooth) |>
  GRanges() |>
  slide_ranges(width=1000000,step=50000)

local_windo_cutoffs <- sliding_window |>
  group_by_overlaps(smooth) |>
  reduce_ranges(local_median =median(score,na.rm=T)) |>
  ungroup()

uncalled <- smooth |>
  #head(50000) |>
  join_overlap_inner(local_windo_cutoffs) |>
  sort() |>
  group_by(seqnames,start,end) |>
  reduce_ranges(smooth=max(smooth),local_median=mean(local_median,na.rm=T)) |>
  mutate(score = smooth/local_median)

uncalled <- uncalled[!is.na(uncalled$score),]

cand <- uncalled |>
  filter(score > 1.5) |>
  reduce_ranges(score=mean(score,na.rm=T)) |>
  mutate(name="possible_collapsed_dup")

#write_bed(cand, "~/Downloads/cand.bed")
write_bed(cand, snakemake@output$bed)
write_bigwig(uncalled, snakemake@output$bw)
