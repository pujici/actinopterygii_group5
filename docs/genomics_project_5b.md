Genome Project: Part 5b

## Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

## Date: Nov 23, 2026
### Version control through GitHub

### How to Run:
### To run this script, save it as genomics_project_5b.sh and execute it in your terminal using Bash. You will need to have internet access to download the necessary files.
### This script should be run in the bash shell. 

### Purpose: To find which genes evolved under ositive slection in the actinopterygii animal group.

### Part 5b: Selection Analysis II

```
Goals:
1. Utilize the protein alignment and phylogentic tree to detect positive selection among genes
2. Create a table to analyze positive selection with Gene IDs and P-Values

```

For the selection analysis:

All gene names should be identical for all species. 
Your selection analysis filtered out genes that did not appear in all 15 species, so per NCBI nomenclature, your resulting genes should all be conserved.


## **Step: Identifying Branch Types**

After codon alignment, positive selction can be detected using BUSTED. This will help to identify where changes in proteins were favored. 

Positive selection is typically episodic; it happens on just a few sites and in just a few branches at a time. We are going to ask the question: Is there evidence that a gene experienced positive selection on at least one site and on a lease one branch of the phylogentic tree?

Types of branches:
            Tips: each of our living species
            Internal: common ancestor of two of our living species
            Stem: common ancestor of all of our living species

Foreground branches are all branches within our group!

They will look like this:

```
((danRer{Foreground}:0.216258,(takRub{Foreground}:0.163596,oryLat{Foreground}:0.160327)1{Foreground}:0.137038)1:0.143796,((xenTro:0.153449,(bufBuf:0.124922,ranTem:0.13334)1:0.0672277)1:0.144548,((musMus:0.0944231,(homSap:0.0521051,bosTau:0.0739498)1:0.0163069)1:0.17709,(anoCar:0.199847,(chrPic:0.0725541,(allMis:0.0892754,(taeGut:0.082916,(anaPla:0.0416859,galGal:0.0559043)1:0.0185855)1:0.0804131)1:0.017815)1:0.0322981)1:0.0468866)1:0.0761)1:0.143796);

```

_Note: In actinopterygii, our fish are connected to the root of the phylogentic tree; there are 4 branches and no stem._

This information can be found in the phylogentic tree **actinopterygii_foreground.nwk** :


## **Step: Selection Analysis with HyPhy**

For selection analysis, you need:
    Inputs: Codon Alignments
            Phylogentic Tree with {Foreground} labels on branches 
    
    Outputs: BUSTED .json files

As a selection analysis, this task should only be perfermed on Single Copy Orthologs- be sure to use your table with only these genes!

The code for this loop will be:

```
while read -r OG
do

# Input 1: codon alignment, Output: results in JSON format
    ALIGNMENT="${SPLITDIR}/noah/${OG}_final_aln.fasta"
    OUTPUT="${SELECTIONDIR}/${OG}_busted.json"

# Run BUSTED, only the branches labeled {Foreground} are tested
    hyphy CPU=2 busted \
        --alignment ${ALIGNMENT} \
        --tree ${TREE} \
        --branches Foreground \
        --output ${OUTPUT} \

done < ${GENE_TABLE}

```

_Note: Only branches of your phylogentic tree labeled with the {foreground} label will be tested._ 


## **Step: Creation of the Selection Table**

.json files are not typically legible for humans, so we need to convert the infromation into a file format that umans can read and compare.

To make this information legible, a table was created that notes only the critcal information: Orthogroup ID, Gene ID, and P-Value for Positive Selection.

To create this table:

```
# Loop over each single copy orthogroup
while read -r OGVARIABLE REST
do
    # Get the gene name (column 3 of the gene table)
    GENE=$(grep -w "^${OGVARIABLE}" ${PATH_GENE_TABLE}/${GENE_TABLE} | awk '{print $3}')

    # Get the p-value for each gene, from the BUSTED output
    P=$(jq -r '."test results"."p-value"' ${SELECTIONDIR}/${OGVARIABLE}_busted.json)

    printf "${OGVARIABLE}\t${GENE}\t${P}\n" >> ${SELECTIONDIR}/busted_all_genes_${GROUP}.tsv

done < ${PATH_GENE_TABLE}/${GENE_TABLE}


#For the markdown report: after the loop, filter the genes with evidence of positive selection (p < 0.05)

awk -F'\t' 'NR==1 || $3 < 0.05' ${SELECTIONDIR}/busted_all_genes_${GROUP}.tsv > ${SELECTIONDIR}/busted_selected_${GROUP}.tsv

# Then, if there are more than 20 genes under positive selection, keep only the first 20 with the lowest p-value (header + 20 genes)

head -n 1 ${SELECTIONDIR}/busted_selected_${GROUP}.tsv > ${SELECTIONDIR}/busted_top20_${GROUP}.tsv
tail -n +2 ${SELECTIONDIR}/busted_selected_${GROUP}.tsv | sort -t$'\t' -k3,3g | head -n 20 >> ${SELECTIONDIR}/busted_top20_${GROUP}.tsv
```


The .json output files show:

>|Orthogroup |  P-value | Gene |
>| --- | ---| ---|
>|OG0006448	| 0.04160047301769587	| FAS |
>|OG0006449	| 0.002229012081241044	| TNFRSF4 |
>|OG0006454	| 0.004750772473916642	| PHF20 |
>|OG0006456	| 0.005276307133116942	| USP36 |
>|OG0006457	| 0.0003123894883782508	| NES |
>|OG0006459	| 0.01562137337702069	| IL20RB |
>|OG0006469	| 0.001537800576505044	| COL5A1 |
>|OG0006477	| 1.275435491665533E-7	| OC90 |
>|OG0006490	| 0.008674621499355439	| SLC7A2 |
>|OG0006493	| 0.0008284082954801986	| COL4A6 |
>|OG0006494	| 0.006710910867003927	| COL4A5 |
>|OG0006502	| 0.0001327511079383115	| HS3ST3A1 |
>|OG0006506	| 0.04976869494545605	| GJA8 |
>|OG0006507	| 0.01587696102624681	| ZIC4 |
>|OG0006514	| 0.003072219333186244	| MC4R |
>|OG0006523	| 0.000001063835230463717 | NKTR |
>|OG0006528	| 3.941291737419306E-15	| CACNA1C |
>|OG0006535	| 0.00003515608625209721| EPB41L2 |
>|OG0006551	| 1.374415309340904E-8	| MAST2 |
>|OG0006552	| 0.000002661877594234419 | MAST4 | 


_This .json file output may generate more than 20 genes under positive selection; only the first 20 genes are shown._

_Genes under positive selection will have a p-value of >0.05._

```
 Our gene enrichment showed:
 - 414 genes lost
 - 797 genes under positive selection
 ```

### Enrichment Results

```
Gene loss - Compared to humans, fish have lost sensory receptors, for example:
- Olfactory receptor activity
- Sensory perception of smell

Positive selection - Compared to humans, cells appear to be responding to DNA damage by stopping cell dividion snd mobilizing repair machinery, for example:
- Mitotic DNA damage checkpoint signaling
- DNA damage checkpoint signaling

In summary, fish lost the ability to sense chemicals in their environment and gained ability to repair damage that may occur to their DNA (perhaps as a result of the loss of chemoreception)
```








