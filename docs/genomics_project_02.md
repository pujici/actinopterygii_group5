# Genome Project: Part II

## Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

## Date: Oct 14, 2026
### Version control through GitHub

### How to Run:
### To run this script, save it as genomics_project_02.sh and execute it in your terminal using Bash. You will need to have internet access to download the necessary files.
### This script should be run in the bash shell. It demonstrates the use of loops to automate tasks.

### Purpose: To organize and download neceassry NCBI files for a genome analysis of three model fish.

### Project Week 2 Deliverables
``` 
- Markdown report per activity
- Script in .sh extension, at least one per activity
- GitHub Repository Updates
```
### Week 2 Activity

### Step 1: 
### Create working directories and create species.txt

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

**Table 1**
| Class | Species | Common name |
| --- | --- | --- |
| Mammals | *Homo sapiens* | Human |
| | *Mus musculus* | Mouse |
| | *Bos taurus* | Cow |
| Birds | *Gallus gallus* | Chicken |
| | *Taeniopygia guttata* | Zebra finch |
| | *Anas platyrhynchos* | Mallard duck |
| Reptiles | *Anolis carolinensis* | Green anole lizard |
| | *Alligator mississippiensis* | American alligator |
| | *Chrysemys picta* | Painted turtle |
| Amphibians | *Xenopus tropicalis* | Western clawed frog |
| | *Rana temporaria* | Common frog |
| | *Bufo bufo* | Common toad |
| Fishes | *Danio rerio* | Zebrafish |
| | *Oryzias latipes* | Medaka |
| | *Takifugu rubripes* | Pufferfish |

```
touch ${INPUTDIR}/species.txt

printf "Danio rerio\nOryzias latipes\nTakifugu rubripes\n" > ${INPUTDIR}/species.txt
```


### Step 2: Download CDS and Proteins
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

    datasets download genome taxon "${SPECIES NAME}" --reference --assembly-source RefSeq --include cds,protein --filename ${INPUTDIR}/"${SPECIES NAME}_genome.zip" 

    unzip ${INPUTDIR}/"${SPECIES NAME}_genome.zip" -d ${INPUTDIR}/"${SPECIES NAME}_genome"

## Download and unzip the genomic data for each species
```

### Step 3: Genome Concatination

```
- Acquire accession number from each species using metadata from NCBI.
- Combine (cat) data files from NCBI into a single output file.
- Convert jsonl file using dataformat tool and add to output_data.
```
```
Syntax:
cat- use command when combining data from multiple locations into a single file

dataformat- converts json files to a human readable format
```
```
cat ${INPUTDIR}/*/ncbi_dataset/data/assembly_data_report.jsonl > ${OUTPUTDIR}/assembly_data_report.jsonl

dataformat tsv genome --inputfile ${INPUTDIR}/assembly_data_report.jsonl -- fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > ${OUTPUTDIR}/genomes_summary.tsv

## Combine the NCBI files from input directory into one document in the output directory

## Create a new summaey file in output directory with column information from jsonl files
```
**Table 2: Actinopterygii Species**
| Class | Species | Common name | Accession Number |
| --- | --- | --- | --- |
| Fishes | *Danio rerio* | Zebrafish | GCF_052040795.2 |
| | *Oryzias latipes* | Medaka | GCF_053564925.1 |
| | *Takifugu rubripes* | Pufferfish | GCF_901000725.3 |

### Step 4: Protein and CDS File Statistics

```
Syntax:
seqkit- manipulate and edit fasta/fastq files.
- Renames files
- Get basic statistics
- Split fasta files

seqkit stats- 
- Input files will be fasta and fastq files files
- Output files will be protein.statistics.txt or CDS.statistics.txt files that are printed in the terminal.
- To run using a loop, you will need to:
1. Select all files in input directory ending in cds.fna
2. Run seqkit stats on each file individually
3. Create file in output data titled cds_statistics.txt (or protein_statistics.txt) that contains all above data
4. Repeat using all protein.faa files instead of cds.fna
```

**Table 3: Protein and CDS Statistics**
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
Statistics differ between the protein and CDS files because protein files contain amino acid sequences while CDS files contain nucleotide sequences. This chnage will affect the length, order, and frequency of bases in each sequence of each species. These changes will cause the statistics to be variable between files.
```