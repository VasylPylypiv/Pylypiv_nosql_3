// Part 4. Supernode detection.

// Top nodes by total number of relationships.
MATCH (n)
WITH n,
     labels(n) AS nodeLabels,
     count { (n)--() } AS degree,
     CASE
       WHEN n:Movie THEN n.title
       WHEN n:Genre THEN n.name
       WHEN n:User THEN 'User ' + toString(n.userId)
       ELSE toString(id(n))
     END AS nodeName
RETURN nodeLabels, nodeName, degree
ORDER BY degree DESC
LIMIT 20;

// Most connected movies by ratings.
MATCH (m:Movie)<-[r:RATED]-(:User)
RETURN m.movieId AS movieId,
       m.title AS title,
       count(r) AS ratings
ORDER BY ratings DESC
LIMIT 20;

// Most active users.
MATCH (u:User)-[r:RATED]->(:Movie)
RETURN u.userId AS userId,
       u.gender AS gender,
       u.age AS age,
       u.occupation AS occupation,
       count(r) AS ratingsGiven
ORDER BY ratingsGiven DESC
LIMIT 20;

// Genre nodes are expected supernodes because many movies point to the same genre.
MATCH (g:Genre)<-[rel:HAS_GENRE]-(m:Movie)
RETURN g.name AS genre,
       count(rel) AS moviesInGenre
ORDER BY moviesInGenre DESC;
