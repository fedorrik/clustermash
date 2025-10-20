import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt
from scipy.cluster.hierarchy import dendrogram, linkage
from scipy.spatial.distance import squareform


# parse table
matrix = pd.read_csv('pairwise_matrix.txt', sep='\t').set_index('sample')
matrix.index.name = ''
print('Matrix shape: ', matrix.shape)
n_samples = matrix.shape[0]

# compute hierarchical clustering
Z = linkage(squareform(matrix), method='average')

# plot dendrogram
print('Plot dendrogram')
dendrogram_width = max(int(round(0.15 * n_samples)), 5)
dendrogram_hight = int(round(dendrogram_width / 3))
plt.figure(figsize=(dendrogram_width, dendrogram_hight))
dendrogram(Z, labels=matrix.index.tolist(), color_threshold=0.041, leaf_rotation=90)
#plt.title('MinHash comparison of marmoset maisie (m1,m2) and baguette (b1,b2) active arrays')
#plt.ylabel('UPGMA Distance')
plt.savefig('dendrogram.png', bbox_inches='tight', dpi=300)
plt.close()

# plot clustermap
print('Plot clustermap')
clustermap_size = max(int(round(0.3 * n_samples)), 5)
ax = sns.clustermap(matrix, row_linkage=Z, col_linkage=Z, figsize=(clustermap_size, clustermap_size), cmap='vlag', annot=False, fmt=".2f", annot_kws={'size': 0})
plt.savefig('clustermap.png')
plt.close()
