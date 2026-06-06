// Part 5. Graph Data Science algorithms.

// 5.1 PageRank on a movie co-rating graph.
MATCH (m1:Movie)<-[r1:RATED]-(u:User)-[r2:RATED]->(m2:Movie)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND id(m1) < id(m2)
WITH m1, m2, count(u) AS weight
WHERE size([(m1)<-[:RATED]-() | 1]) > 20
  AND size([(m2)<-[:RATED]-() | 1]) > 20
WITH m1, m2, weight
ORDER BY weight DESC
LIMIT 50000
MERGE (m1)-[co:CO_RATED]-(m2)
SET co.weight = weight;

CALL gds.graph.project(
  'movieGraph',
  'Movie',
  { CO_RATED: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

CALL gds.pageRank.stream('movieGraph', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS movie, score
RETURN movie.movieId AS movieId,
       movie.title AS title,
       movie.year AS year,
       score
ORDER BY score DESC
LIMIT 10;

CALL gds.graph.drop('movieGraph');
MATCH ()-[co:CO_RATED]-() DELETE co;

// 5.2 Louvain communities for similar users.
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating = 5 AND r2.rating = 5 AND id(u1) < id(u2)
WITH u1, u2, count(m) AS weight
WHERE weight >= 3
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 30000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight,
    sim.distance = 1.0 / toFloat(weight);

CALL gds.graph.project(
  'userSimilarity',
  'User',
  { SIMILAR: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

CALL gds.louvain.write('userSimilarity', {
  relationshipWeightProperty: 'weight',
  writeProperty: 'communityId'
})
YIELD communityCount, modularity
RETURN communityCount, modularity;

MATCH (u:User)
WHERE u.communityId IS NOT NULL
WITH u.communityId AS communityId, count(u) AS users
RETURN communityId, users
ORDER BY users DESC
LIMIT 10;

MATCH (u:User)-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WHERE u.communityId IS NOT NULL AND r.rating >= 4
WITH u.communityId AS communityId, g.name AS genre, count(*) AS votes
ORDER BY communityId, votes DESC
WITH communityId, collect({genre: genre, votes: votes})[0..3] AS topGenres
RETURN communityId, topGenres
ORDER BY communityId
LIMIT 20;

CALL gds.graph.drop('userSimilarity');
MATCH ()-[sim:SIMILAR]-() DELETE sim;

// 5.3 Dijkstra shortest path between users on the user similarity graph.
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating = 5 AND r2.rating = 5 AND id(u1) < id(u2)
WITH u1, u2, count(m) AS weight
WHERE weight >= 3
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 30000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight,
    sim.distance = 1.0 / toFloat(weight);

CALL gds.graph.project(
  'userGraph',
  'User',
  { SIMILAR: { orientation: 'UNDIRECTED', properties: 'distance' } }
)
YIELD graphName, nodeCount, relationshipCount;

MATCH (source:User)-[strong:SIMILAR]-(target:User)
WITH source, target, strong
ORDER BY strong.weight DESC
LIMIT 1
CALL gds.shortestPath.dijkstra.stream('userGraph', {
  sourceNode: id(source),
  targetNode: id(target),
  relationshipWeightProperty: 'distance'
})
YIELD totalCost, nodeIds, costs
RETURN source.userId AS sourceUserId,
       target.userId AS targetUserId,
       strong.weight AS directSimilarityWeight,
       totalCost,
       [nodeId IN nodeIds | gds.util.asNode(nodeId).userId] AS userPath,
       size(nodeIds) - 1 AS hops,
       costs;

CALL gds.graph.drop('userGraph');
MATCH ()-[sim:SIMILAR]-() DELETE sim;
