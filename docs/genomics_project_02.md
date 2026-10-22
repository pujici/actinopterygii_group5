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

**Table 2: Actinopterygii Species**
| Class | Species | Common name | Accession | Assembly | Genes |
| --- | --- | --- | --- | --- | --- |
| Mammals | *Homo sapiens* | Human | GCF_000001405.40 | GRCh38.p14 | 20076 |
| | *Mus musculus* | Mouse | GCF_000001635.27 | GRCm39 | 22198 |
| | *Bos taurus* | Cow | GCF_002263795.3 | ARS-UCD2.0 | 21667 |
| Birds | *Gallus gallus* | Chicken | GCF_016699485.2 | bGalGal1.mat.broiler.GRCg7b | 18023 |
| | *Taeniopygia guttata* | Zebra finch | GCF_048771995.1 | bTaeGut7.mat | 16799 |
| | *Anas platyrhynchos* | Mallard duck | GCF_047663525.1 | IASCAAS_PekinDuck_T2T | 17676 |
| Reptiles | *Anolis carolinensis* | Green anole lizard | GCF_035594765.1 | rAnoCar3.1.pri | 20447 |
| | *Alligator mississippiensis* | American alligator | GCF_030867095.1 | rAllMis1 | 20269 |
| | *Chrysemys picta bellii* | Painted turtle | GCF_011386835.1 | ASM1138683v2 | 25216 |
| Amphibians | *Xenopus tropicalis* | Western clawed frog | GCF_000004195.4 | UCB_Xtro_10.0 | 21901 |
| | *Rana temporaria* | Common frog | GCF_905171775.1 | aRanTem1.1 | 23707 |
| | *Bufo bufo* | Common toad | GCF_905171765.1 | aBufBuf1.1 | 21517 |
| Fishes | *Danio rerio* | Zebrafish | GCF_052040795.2 | GRCz13ab | 28509 |
| | *Oryzias latipes* | Medaka | GCF_053564925.1 | Olatipes_Hd-rR_3.1 | 23581 |
| | *Takifugu rubripes* | Pufferfish | GCF_901000725.3 | fTakRub1.3 | 22090 |

~~~
Column Description

-Class: The group that the species belong to.

-Species: The scientific/latin name written in the order of genus and species

-Common Name: Frequently used English name of the species

-Accession: The NCBI RefSeq assembly ID, a unique identifier for one genome assembly.

-Assembly: This refers to what is known as the name of the genome build which is given by the group that produced it. For example, `GRCh38.p14` is the Genome Reference Consortium's human build 38, patch 14.

-Genes: This is then number of rprotein coding genes that are annotated in the assembly.


Statistics differ between the protein and CDS files because protein files contain amino acid sequences while CDS files contain nucleotide sequences. This chnage will affect the length, order, and frequency of bases in each sequence of each species. These changes will cause the statistics to be variable between files.

~~~