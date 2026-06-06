// Part 3. Cypher queries of increasing complexity.

// Query 1. Thriller movies with average rating above 4.0.
MATCH (m:Movie)-[:HAS_GENRE]->(:Genre {name: 'Thriller'})
MATCH (m)<-[r:RATED]-(:User)
WITH m, avg(r.rating) AS avgRating, count(r) AS ratingCount
WHERE avgRating > 4.0
RETURN m.movieId AS movieId,
       m.title AS title,
       round(avgRating * 100.0) / 100.0 AS avgRating,
       ratingCount
ORDER BY avgRating DESC, ratingCount DESC
LIMIT 10;

// Query 2. Users who gave rating 5 to more than 50 movies.
MATCH (u:User)-[r:RATED]->(:Movie)
WHERE r.rating = 5
WITH u, count(r) AS fiveStarRatings
WHERE fiveStarRatings > 50
RETURN u.userId AS userId,
       u.gender AS gender,
       u.age AS age,
       u.occupation AS occupation,
       fiveStarRatings
ORDER BY fiveStarRatings DESC
LIMIT 10;

// Query 3. Movies that users 1 and 2 both rated highly.
MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.movieId AS movieId,
       m.title AS title,
       r1.rating AS user1Rating,
       r2.rating AS user2Rating
ORDER BY m.title
LIMIT 10;

// Query 4. Genres with stable high ratings.
MATCH (:User)-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WITH g, avg(r.rating) AS avgRating, count(r) AS ratingCount
WHERE ratingCount >= 1000
RETURN g.name AS genre,
       round(avgRating * 100.0) / 100.0 AS avgRating,
       ratingCount
ORDER BY avgRating DESC, ratingCount DESC;

// Query 5. Recommendation: similar users also watched.
MATCH (target:User {userId: 1})-[targetRating:RATED]->(liked:Movie)<-[similarRating:RATED]-(similar:User)
WHERE targetRating.rating >= 4
  AND similarRating.rating >= 4
  AND target <> similar
WITH target, similar, count(DISTINCT liked) AS overlap
WHERE overlap >= 3
MATCH (similar)-[recRating:RATED]->(candidate:Movie)
WHERE recRating.rating >= 4
  AND NOT EXISTS {
    MATCH (target)-[:RATED]->(candidate)
  }
WITH candidate,
     count(DISTINCT similar) AS similarUsers,
     avg(recRating.rating) AS avgSimilarUserRating,
     sum(overlap) AS tasteScore
RETURN candidate.movieId AS movieId,
       candidate.title AS title,
       similarUsers,
       round(avgSimilarUserRating * 100.0) / 100.0 AS avgSimilarUserRating,
       tasteScore
ORDER BY tasteScore DESC, avgSimilarUserRating DESC, similarUsers DESC
LIMIT 10;

// Query 6. Shortest connection chain between two users through shared movies.
MATCH path = shortestPath((u1:User {userId: 1})-[:RATED*..6]-(u2:User {userId: 2}))
RETURN [node IN nodes(path) |
          CASE
            WHEN node:User THEN 'User ' + toString(node.userId)
            WHEN node:Movie THEN 'Movie ' + node.title
            ELSE labels(node)[0]
          END
       ] AS chain,
       length(path) AS pathLength;
