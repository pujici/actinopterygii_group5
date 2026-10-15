# Genome Project: Part II
### Group members: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul
### Date: October 12, 2026


### Project Deliverables
``` 
- Markdown report per activity
- Script in .sh extension, at least one per activity
- Upload everything to GitHub
- Work collaboratively to ensure project success
```
### Week 2 Activity

### Step 1: 
### Create working directories

```
Go to working directory and add three subdirectories:
- Input data: Raw data. Never modified, just directly from NCBI.
- Analysis: Intermediate files in progress.
- Output data: Final results.
```

```
- Inside input_data, create a file named species.txt.
- Write down the scientific names from Table 1 (actinopterygii group).
```

**Table 1: Actinopterygii Species**
| Class | Species | Common name |
| --- | --- | --- |
| Fishes | *Danio rerio* | Zebrafish |
| | *Oryzias latipes* | Medaka |
| | *Takifugu rubripes* | Pufferfish |

```
touch ${INPUTDIR}/species.txt

printf "Danio rerio\nOryzias latipes\nTakifugu rubripes\n" > ${INPUTDIR}/species.txt
```


### Download CDS and Proteins
```
- Use database tool to download the genome taxon for all species on species.txt.

- Creating a loop logic:
1. Pull species identification from species.txt.
2. Download associated NCBI file.
3. Loop should continue by renaming CDS and protein files with associated species name from species.txt.
4. Ensure all renamed files copied into input_data.
```

```
while read -r "SPECIES NAME" in $(${INPUTDIR}/species.txt); do
    ##Download and unzip the genomic data for each species
    datasets download genome taxon "${SPECIES NAME}" --reference --assembly-source RefSeq --include cds,protein --filename ${INPUTDIR}/"${SPECIES NAME}_genome.zip"
    unzip ${INPUTDIR}/"${SPECIES NAME}_genome.zip" -d ${INPUTDIR}/"${SPECIES NAME}_genome"
```

### Genome Con-Catination

```
- Acquire accession number from each species using metadata from NCBI.
- Combine (cat) data files from NCBI into a single output file.
- Convert jsonl file using dataformat tool and add to output_data.
```
```
!Syntax!
cat; use command when combining data from multiple locations into a single file

dataformat; converts json files to a human readable format
```
```
cat ${INPUTDIR}/*/ncbi_dataset/data/assembly_data_report.jsonl > ${OUTPUTDIR}/assembly_data_report.jsonl

dataformat tsv genome --inputfile ${INPUTDIR}/assembly_data_report.jsonl -- fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > ${OUTPUTDIR}/genomes_summary.tsv
```
**Table 1: Actinopterygii Species**
| Class | Species | Common name | Accession Number |
| --- | --- | --- | --- |
| Fishes | *Danio rerio* | Zebrafish | GCF_052040795.2 |
| | *Oryzias latipes* | Medaka | GCF_053564925.1 |
| | *Takifugu rubripes* | Pufferfish | GCF_901000725.3 |

### Protein and CDS File Statistics

```
!Syntax!
seqkit; manipulate and edit fasta/fastq files.
- Renames files
- Get basic statistics
- Split fasta files

seqkit stats; 
- Input files will be fasta and fastq filesfiles
- Output files will be protein.statistics.txt or CDS.statistics.txt that are printed in terminal.
- To run using a loop, you will need to:
1. Select all files in input directory ending in cds.fna
2. Run seqkit stats on each file individually
3. Create file in output data titled cds_statistics.txt that contains all above data
4. Repeat using all protein.faa files instead of cds.fna
```

**Table 2: Protein and CDS Statistics**
| Class | Species | Common name | Accession Number |
| --- | --- | --- | --- |
| Fishes | *Danio rerio* | Zebrafish | x |
| | *Oryzias latipes* | Medaka | x |
| | *Takifugu rubripes* | Pufferfish | x |

EDIT LATER 

```
Column 1:
Column 2:
Column 3:
Column 4:
```

```
Statistics differ between protein and CDS files. Protein files would contain amino acid sequences, CDS files contain nucleotide sequences. This would change length, order, and frequency of bases in each sequence according to species. 
```