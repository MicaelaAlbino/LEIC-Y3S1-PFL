import qualified Data.List
import qualified Data.Array
import qualified Data.Bits

-- PFL 2024/2025 Practical assignment 1

type City = String
type Path = [City]
type Distance = Int

type RoadMap = [(City,City,Distance)]

-- this function takes a RoadMap map and returns a list of all the cities in the map
cities :: RoadMap -> [City]
cities [] = [] -- if the RoadMap is empty, there are no cities
cities map = Data.List.nub ([x | (x,_,_) <- map] ++ [x | (_,x,_) <- map]) -- the two list comprehensions are used to obtain all the cities in the map by putting all the cities in the
                                                                        -- RoadMap elements in a sibgle list. Then the Data.List.nub removes the duplicated cities


-- this function takes a Roadmap map and two cities and returns True if the cities are adjacent in the map or False otherwise
areAdjacent :: RoadMap -> City -> City -> Bool
areAdjacent [] _ _ = False -- if the RoadMap is empty, there are no adjacent cities
areAdjacent map city1 city2
    | list == [] = False -- if there isn't one element in the RoadMap with the two cities, then the list comprehension will return an empty list -> the cities are not adjacent
    | list /= [] = True
    where list = [(c1,c2) | (c1,c2,_) <- map, (((c1 == city1) && (c2 == city2)) || ((c1 == city2) && (c2 == city1)))] -- this list comprehension searches for a element in the RoadMap
                                            -- that contains the two cities (meaning that they are adjecent), and creates a list with a tuple with the two cities if they are adjacent


-- taking a RoadMap, this function returns a Just value with the distance between two cities if they are adjacent, and Nothing if the cities are not adjacent
-- We decided to implement this function with recursion
distance :: RoadMap -> City -> City -> Maybe Distance
distance [] _ _ = Nothing -- if the RoadMap is empty, there are no cities so distance is Nothing
distance rmap city1 city2
    |c1 == city1 && c2 == city2 = Just dist -- if the cities in the first element of the RoadMap are the cities we desire to know the distance, we have access to the distance between them and we can return Just distance
    |c2 == city1 && c1 == city2 = Just dist
    |otherwise = distance (tail rmap) city1 city2 -- if the cities in the first element of the RoadMap are not the cities we want, we call the function recursively with the tail of the RoadMap
    where (c1,c2,dist) = head rmap -- we take the first element of the RoadMap and see if the cities correspond to the two cities we want to know the distance between


-- this function takes a RoadMap and a city and returns the cities adjacent to that particular city and the respective distances to them
-- We decided to implement this function with recursion
adjacent :: RoadMap -> City -> [(City,Distance)]
adjacent [] _ = [] -- if the RoadMap is empty, there are no cities so return empty list
adjacent rmap city
    |c1 == city = (c2, dist) : adjacent (tail rmap) city -- when we find a RoadMap element with the particular city we want, we append the adjacent city and the distance to the list
    |c2 == city = (c1, dist) : adjacent (tail rmap) city -- of adjacent cities and call recursively the function with the tail of the RoadMap to find the rest of the adjacent cities
    |otherwise = adjacent (tail rmap) city -- if in the first element of the RoadMap there isn't city we want, we call the function recursively with the tail of the RoadMap
    where (c1,c2,dist) = head rmap -- we take the first element of the RoadMap to see if one of the cities corresponds to the city we want to know the adjacent cities


-- auxiliar function used to compute the sum of two Maybe Ints
maybeSum :: Maybe Int -> Maybe Int -> Maybe Int
maybeSum (Just x) (Just y) = Just (x + y)
maybeSum _ Nothing = Nothing
maybeSum Nothing _ = Nothing


-- this function takes a RoadMap and a Path of cities and returns the sum of the distances between all the consecutive pairs of cities in a Just value
-- if a pair of cities are not adjacent, the distance of the path will be Nothing
-- we can use the previous function distance to know the distance between two cities
pathDistance :: RoadMap -> Path -> Maybe Distance
pathDistance [] _ = Nothing -- if RoadMap is empty, distance is Nothing
pathDistance _ [] = Just 0 -- if Path is empty, distance is 0
pathDistance _ [_] = Just 0 -- if Path has only one city, distance is 0
pathDistance rmap (c1:c2:t)
    |distance rmap c1 c2 == Nothing = Nothing -- if the distance between two cities is Nothing, they are not adjacent, the path distance is Nothing
    |otherwise =  maybeSum (distance rmap c1 c2) (pathDistance rmap (c2:t)) -- if the distance between two cities is a Just Value, we sum that value with the distance between the rest of pairs of cities


-- auxiliar function that takes a city and a list of cities and returns the amount of times a city appears in the list
countElementList :: City -> [City] -> Int
countElementList _ [] = 0 -- if the ciy list is empty, the city appears 0 times in the list
countElementList city (c1:t)
    |city == c1 = 1 + countElementList city t -- if the first element is the desired city, the amount of times it appears is 1 + the amount of times it appears in the tail of the list
    |otherwise = countElementList city t -- if the first element is not the desired city, the amount of times it appears is 0 + the amount of times it appears in the tail of the list


-- auxiliar function that takes a RoadMap and returns a list with all the cities and respective degree (amount of edges connecting to other cities)
romeaux :: RoadMap -> [(City, Int)]
romeaux rmap = do
    let list = [city | (city,_,_) <- rmap] ++ [city | (_,city,_) <- rmap] -- list comprehension will create a list with all of the cities and each city will appear a degree amount of times
    [(city, countElementList city list) | city <- cities rmap] -- return a list of each city in the RoadMap and the respective degree (using countElementList to count the amount of times the city appears in the list)


-- this function takes a RoadMap and returns the names of the cities with the highest number of roads connecting to them
rome :: RoadMap -> [City]
rome [] = [] -- if the RoadMap is empty, the result will be a empty list
rome rmap = [city | (city,count) <- numbrEdges, count == mxEdges] -- return the list of cities that have the highest degree
    where
        numbrEdges = romeaux rmap -- numbrEdges is a list of the cities and the respective amount of edges connecting to them
        mxEdges = maximum [count | (_, count) <- numbrEdges] -- mxEdges is the highest degree in the numbrEdges list


-- auxiliar function that performs a dfs through the RoadMap, this function takes a RoadMap,
-- a city being visited and a list with the cities marked as "visited" and returns the list
-- of all cities visited
dfs :: RoadMap -> City -> [City] -> [City]
dfs [] _ visited = Data.List.nub visited
dfs rmap city visited
    | elem city visited = Data.List.nub visited -- if the city we want to visit is already in the visited list, we return the visited list
    | otherwise = foldr (\ngbr acc -> dfs rmap ngbr (visited ++ [city]) ++ acc) (visited ++ [city]) ngbrs
    where ngbrs=[c1 | (c1, c2, _) <- rmap, c2 == city, not (elem c1 visited)] ++
                [c2 | (c1, c2, _) <- rmap, c1 == city, not (elem c2 visited)]
    -- if the city we want to visit is not already in the visited list, we call dfs with it's neighbor and update the visited list to include the initial city


-- auxiliar function that takes a RoadMap and a city and returns True if a city can reach all of the cities in the RoadMAp
canReachAll :: RoadMap -> City -> Bool
canReachAll [] _ = False
canReachAll rmap city = and [canReach rmap city c | c <- cities] -- create a list of booleans, each element if True if a city can be reached starting from the initial city
    where
    cities = Data.List.nub [c1 | (c1, _, _) <- rmap] ++ Data.List.nub [c2 | (_, c2, _) <- rmap]


-- auxiliar function that takes a RoadMap and two cities and returns True if there is a path connecting the two cities
canReach :: RoadMap -> City -> City -> Bool
canReach [] _ _ = False
canReach rmap from to = to `elem` dfs rmap from [] -- there is a path connecting the two cities if the second city is in the dfs visited list of the first city


-- this function takes a RoadMap and returns a boolean indicating whether all the cities in the graph are connected in the roadmap
isStronglyConnected :: RoadMap -> Bool
isStronglyConnected [] = False
isStronglyConnected rmap = and [canReachAll rmap city | city <- (cities rmap)] -- if all of the cities can reach all the other cities, the RoadMap has only one connected component
-- we generate an array of bools indicating wether a city can reach all of the other cities. If one of the values in the array is False, there are more than one strongly connected component


type AdjMatrix = Data.Array.Array (Int,Int) (Maybe Distance)
type PriorityQueue = [(Distance, Int)]
type MinimumDistance = [(Int, Distance)]
type Visited = [Int]
type PreviousCity = [(Int,Int)]
type CityPaths = [(Int,[[Int]])]
type CityMap = Data.Array.Array (Int) (City)


-- make map of codes for each city, each City (String) corresponds to an Int
-- usefull for searching for a String (City) and getting the respective code
-- used in shortestPath to get codes of src and dest cities
labelToInt :: RoadMap -> [(String, Int)]
labelToInt rmap = zip cities [1..]
    where cities = Data.List.nub ([x | (x,_,_) <- rmap] ++ [y | (_,y,_) <- rmap] )


-- make array where indexes are the codes for each city
-- used to retrieve the city names for paths, when returning from shortestPath 
-- used for getting edge weights between cities, when making matrix
nameToCode :: [City] -> CityMap
nameToCode cities = Data.Array.array ((1), (totalCities)) [(code, name) | (code,name) <- zip [1.. totalCities] cities]
    where totalCities = length cities


-- retrives corresponding city name from the city code given 
getNameFromCode :: CityMap -> Int -> City
getNameFromCode cityMap c = cityMap Data.Array.!c


-- helper function when making matrix
-- used to get the distance between two cities (given their codes) in the cityMap array
getDistCitiesFromCode :: RoadMap -> CityMap -> Int -> Int -> Maybe Distance
getDistCitiesFromCode rmap cityMap c1 c2
    | null rmap || null cityMap || c1 < 1 || c2 < 1 = Nothing
    -- |cName1 == Nothing || cName2 == Nothing = Nothing
    | otherwise =  distance rmap cName1 cName2
    where cName1 = getNameFromCode cityMap c1
          cName2 = getNameFromCode cityMap c2


-- given a roadMap, make a corresponding matrix, where the indexes are the city codes
-- the matrix is a bidirectional array, of size n * n, where n is the amount of cities in the graph
convertRMapToMatrix :: RoadMap -> AdjMatrix
convertRMapToMatrix rmap = Data.Array.array ((1, 1), (n, n)) [((c1, c2), dist) | c1 <-[1..n],  c2 <-[1..n], let dist = getDistCitiesFromCode rmap cityMap c1 c2  ]
    where cityList = cities rmap
          n = length cityList
          cityMap = nameToCode cityList


-- given a list of tuples (City,code) and the City name, retrieve the corresponding code
findCityCode :: [(String, Int)] -> City -> Int
findCityCode conversion c
    | null foundCode = -1
    | otherwise = snd (head foundCode)
    where foundCode = [(c1,val) | (c1,val) <- conversion, c1 == c]


-- transform a list of paths where each element is a code (Int) to a list of Paths, where each element is a String (City)
-- by iterating through paths, getting the corresponding String and making a new list
-- used by shortestPathAux, to convert the resulting paths into the desired output
convertPath :: CityMap -> [[Int]] -> [Path]
convertPath cityMap paths = map (\p -> [name | code <- p, let name = getNameFromCode cityMap code]) paths


-- for a city code, retrieve all its paths 
-- used to get all paths of the DESTINATION City in shortestPath
getPaths :: CityPaths -> Int-> [[Int]]
getPaths allPaths node = [p ++ [node] | p <- aux, p /= []]
    where aux =  (snd . (head . filter (\(x,_) -> x == node))) allPaths
    --(\n paths-> snd . head . filter(\(x,_) -> x == n) )

-- function that gets NOT VISITED neigs of a city
-- check row of city node in matrix (node,n) 
-- where the cell value is NOT Nothing, get respective column index (n), that is the code of the neig City
-- return all the neig codes of cities that are not on the visited list
getNeigs :: Int -> Int -> AdjMatrix -> Visited -> [Int]
getNeigs totalCities node rmatrix  visited =  (filter (`notElem` visited) . filter (\neig -> rmatrix Data.Array.!(node,neig) /= Nothing)) [1..totalCities]


-- obtain the new minimum distance of the neighbours, comparing their current min dist and dist(previousNode) + Weight of (previousNode,neig)
-- minDNode -> minimum dist of previous node
-- newWeights -> dist(previousNode) + Weight of (previousNode,neig)
-- mins -> list of the neighbour nodes where their min dist can be minimized to dist(previousNode) + Weight of (previousNode,neig)
getNewDistOfNeigs :: AdjMatrix -> [Int] -> Int -> MinimumDistance -> [(Int,Distance)]
getNewDistOfNeigs distMatrix neigs node currentMinDists = mins
    where minDNode = (snd . (head . filter (\(aNode,_) -> aNode == node))) currentMinDists
          currentMinDistsNeigs = filter (\(x, _) -> x `elem` neigs) currentMinDists
          weights =  [(neig, value) | neig <- neigs, Just value <- [distMatrix Data.Array.!(node, neig)]]
          newWeights = map (\(a, b) -> (a, b + minDNode)) weights
          mins = [(n1, newD)| (n1,newD) <- newWeights, (n2,currD) <- currentMinDistsNeigs, n1 == n2, newD < currD]


-- update the min distances for the neighbours in the MinimumDistance list
updateMinDistNeigs :: [(Int,Distance)] -> MinimumDistance -> MinimumDistance
--updateMinDistNeigs newNeigDists oldMinDists = map (\(node,dist) -> if (node,_) `elem` newNeigDists then Data.List.find (\(x, _) -> x == node) else (node,dist) ) oldMinDists
updateMinDistNeigs newNeigDists = map (\(node, dist) ->
        case Data.List.find (\(x, _) -> x == node) newNeigDists of
            Just (_, newDist) -> (node, newDist)  -- Update with the new distance if found
            Nothing           -> (node, dist)     -- Keep the original distance if not found
    )


-- for each neig where the min dist was updated, if said neig is the the PQ, update their distance
-- if not, add the tuple (minDist,neig) to the end of the PQ
updatePriorityQueueRecursive :: [(Int,Distance)] -> PriorityQueue -> PriorityQueue
updatePriorityQueueRecursive [] oldPq = oldPq
updatePriorityQueueRecursive neigNewDists oldPq
    | Data.List.find (\(_, x) -> x == node) oldPq == Nothing = updatePriorityQueueRecursive (tail neigNewDists) (oldPq ++ [(dist,node)])
    | otherwise = updatePriorityQueueRecursive (tail neigNewDists) modifiedPq
    where (node,dist) = head neigNewDists
          modifiedPq = map (\(d,n) -> if n == node then (dist,n) else (d,n)) oldPq


-- get the neigs where their new minimum distance is the same as their previous one
-- auxiliar function for updatePathsEqual
getEqualDistNeigs :: AdjMatrix -> [Int] -> Int -> MinimumDistance -> [Int]
getEqualDistNeigs distMatrix neigs node currentMinDists = [x | (x,_) <- equalAux]
    where minDNode = (snd . (head . filter (\(aNode,_) -> aNode == node))) currentMinDists
          currentMinDistsNeigs = filter (\(x, _) -> x `elem` neigs) currentMinDists
          weights =  [(neig, value) | neig <- neigs, Just value <- [distMatrix Data.Array.!(node, neig)]]
          newWeights = map (\(a, b) -> (a, b + minDNode)) weights
          equalAux = [(n1, newD)| (n1,newD) <- newWeights, (n2,currD) <- currentMinDistsNeigs, n1 == n2, newD == currD]


-- update the paths of all neigs where their new minimum distance is smaller than their previous one
-- their paths are replaced with the paths from the previous node, with said node appended to the end of each path
updatePathsSmaller :: [Int] -> Int -> CityPaths -> CityPaths
updatePathsSmaller nodes prev oldPaths = map (\ (city, paths) -> if city `elem` nodes then (city, previousPaths) else (city, paths)) oldPaths
    where previousPathsAux = head [ p | (n, p) <- oldPaths, n == prev]
          previousPaths = [pN | p <- previousPathsAux, let pN = p ++ [prev] ]


-- update the paths of all neigs where their minimum distance is equal to their previous one
-- add the previous node paths (with previous node appended) to the list of their current paths
updatePathsEqual :: [Int] -> Int -> CityPaths -> CityPaths
updatePathsEqual nodes prev oldPaths = map (\ (city, paths) -> if city `elem` nodes then (city, paths ++ prevPaths) else (city, paths)) oldPaths
    where previousPathsAux = head [ p | (n, p) <- oldPaths, n == prev]
          prevPaths = [pN | p <- previousPathsAux, let pN = p ++ [prev] ]

-- update the paths of each neighbour
updatePaths :: [Int] -> [Int] -> Int -> CityPaths -> CityPaths
updatePaths [] [] _ paths = paths
updatePaths [] smallerD prev oldPaths = updatePathsSmaller smallerD prev oldPaths
updatePaths equalD [] prev oldPaths =  updatePathsEqual equalD prev oldPaths
updatePaths equalD smallerD prev oldPaths = updatePathsEqual equalD prev smallerUpdtPaths
    where smallerUpdtPaths = updatePathsSmaller smallerD prev oldPaths

-- recursive function for shortestPath
{-
ends if:
    - the destination is reached and all its neighbours were explored (dest is marked visited), that is, all minimum paths were explored
    - there are no nodes left to explore (priority queue is empty)
responsible for:
    - getting neigs of current node that have not been visited;
    - updating their minimum distance and path if necessary
    - updating the priority queue list
    - updating the visited list
    - calling next iteration of itself, with the next node to explore,
      where the next node is the one closest (first node to appear on the priority queue, with the smaller distance)
-}
shortestPathRecursive :: Int -> AdjMatrix -> MinimumDistance -> PriorityQueue -> Visited -> CityPaths -> Int -> Int -> [[Int]]
shortestPathRecursive totalCities rmatrix minDist pq visited paths src dest
    | dest `elem` visited = getPaths paths dest
    | null pq = getPaths paths dest
    | otherwise = do
        let neigs = getNeigs totalCities src rmatrix updtVisited
            newDists = getNewDistOfNeigs rmatrix neigs src minDist -- BK OK
            pqWithoutSrc = filter (\(_, y) -> y /= src) pq
            updtVisited = visited ++ [src] -- set current node to visited
            neigsWithSameDist = (getEqualDistNeigs rmatrix neigs src minDist)
            updtMinDist = updateMinDistNeigs newDists minDist
            updtPq = updatePriorityQueueRecursive newDists pqWithoutSrc
            updtPaths = updatePaths  neigsWithSameDist [x | (x,_) <- newDists] src paths
            closestDistInQueue = minimum [d | (d,_) <- updtPq]
            newSrc = (snd . head . filter (\(d,_) -> d == closestDistInQueue)) updtPq -- get first element in list, where the distance is minimum

        shortestPathRecursive  totalCities rmatrix updtMinDist updtPq updtVisited updtPaths newSrc dest

-- auxiliar function for shortestPath
-- calls recursive function
-- converts paths of codes into paths of Strings (cities)
shortestPathAux :: CityMap -> Int -> AdjMatrix -> MinimumDistance -> PriorityQueue -> Visited -> CityPaths -> Int -> Int -> [Path] --[[Int]]
shortestPathAux cityMap totalCities adjmatrix minDist pq visited cityPaths src dest = convertPath cityMap (shortestPathRecursive totalCities adjmatrix minDist pq visited cityPaths src dest)

-- checks if given cities exist in graph
-- sets up data structures
-- calls shortestPathAux to get return value
shortestPath :: RoadMap -> City -> City ->  [Path] 
shortestPath [] _ _ = []
shortestPath rmap c1 c2
    | c1 `notElem` citiesList || c2 `notElem` citiesList = []
    | otherwise = shortestPathAux cityMap (length citiesList) rmatrix minDistMap [(0, key)] [] cityPaths key dest
     where  conversion = labelToInt rmap
            citiesList = cities rmap
            rmatrix = convertRMapToMatrix rmap
            minDistMapEmpty = [(c, d) | let d = 1000000, c <- [1 ..length citiesList]]
            cityMap = nameToCode citiesList
            key =  findCityCode conversion c1 --head [code | (code, c1) <- cityMap]
            dest = findCityCode conversion c2 --head [code | (code, c2) <- cityMap]
            minDistMap = map (\(x, y) -> if x == key then (x, 0) else (x, y)) minDistMapEmpty
            cityPaths = [ (c, [[]]) | c <- [1..length citiesList]]



type Memo = Data.Array.Array (Int,Int) (Maybe Distance, [Int])


-- used by travelSalesRecursive, also calls travelSalesRecursive
-- function used to get the distance and path for the neighbours of a city that is being analized in travelSalesRecursive
-- iterates through the neigs list by calling itself recursively with the tail of the neigs list
-- for the head of the list (nneig) and the corresponding visited mask (updtvisitedMask),
-- it calls travelSalesRecursive to get a new Memo array with the updated (dist,path) value
-- the resulting memo has all the values for the citys neighbours with the respective visited mask
exploreNeigsRecursive:: Int -> [Int] -> Int -> AdjMatrix -> Memo -> Int -> Memo
exploreNeigsRecursive _ [] _ _ memo _ = memo
exploreNeigsRecursive src (nneig:neigs) total dists memo visitedMask = exploreNeigsRecursive src neigs total dists newMemo visitedMask
    where newMemo = travelSalesRecursive src total dists memo nneig updtvisitedMask
          updtvisitedMask = Data.Bits.setBit visitedMask nneig


-- Auxiliar function for travelSalesRecursive
-- This function receives the total amount of cities, the current city being processed, the adjacent matrix
-- with the distance between the cities and a bit mask representing the cities already marked as visited
-- This function returns the neighbours of the current city which have not been visited
getNeigUnvisitedCities :: Int -> Int -> AdjMatrix -> Int -> [Int]
getNeigUnvisitedCities total node rmatrix visitedMask = [n | n <- neigs, not (Data.Bits.testBit visitedMask n) ]
    where neigs = filter (\neig -> rmatrix Data.Array.!(node,neig) /= Nothing) [1..total]


-- auxiliar function for travelSalesRecursive
{-
Takes the neighbours of a city and updates the citys distance and path 
based on the minimum value of weight(city,neighbour) + dist(neighbour)
It's used to calculate the citys values in memo when they have not been calculated yet (dist is set to -1)
Variables:
-neigDists is a list of (dist,path) for each neighbour with their respective visited mask, that is,
    the citys visited mask with the neighbours bit set
-neigMins represents the neighbours and their respective tuple values in Memo -> [(neig, (dist,path))]
-minDists is a list of the neighbours and the respective sum of their distance with weight(city,neighbour)
    where dist(neig,visitedNeig) is not Nothing 
-minTotalDists is the minimum of all sums
-to obtain closestNeigMemo: a list of (dist, neig:path) is made, dist is the minimum sum,
    neig is the neighbour related to said sum and path is neigs path, then its selected the head of the list,
    and that tuple has the updated values of distance and path for the (city,visited mask) index in Memo
If the city in question does not have any unvisited neighbours, or it's neighbours all have Nothing as their distance,
the Memo returned will have (Nothing,[]) as the value for index (city,visited mask)
-}
minimizeDistance :: AdjMatrix -> Memo -> [Int] -> Int -> Int -> Memo
minimizeDistance rmatrix memo [] city visited = memo Data.Array.// [((city, visited), (Nothing,[]))]
minimizeDistance rmatrix memo neigs city visited
    |minDists == [] = memo Data.Array.// [((city, visited), (Nothing,[]))]
    |otherwise = memo Data.Array.// [((city,visited), closestNeigMemo)]
    where neigDists = [memo Data.Array.!(n , Data.Bits.setBit visited n) | n <- neigs] 
          neigMins = zip neigs neigDists 
          minDists = [(n, maybeSum d (rmatrix Data.Array.!(city, n))) | (n,(d,_)) <- neigMins, d /= Nothing] --  distances from all neigs excluding Nothing dists

          minTotalDists = minimum [d | (_,d) <- minDists] -- the minimum distance
          closestNeigMemo = head [(d, n1:p) | (n1,d) <- minDists, d == minTotalDists, (n2,(_,p)) <- neigMins, n1 == n2 ]


{-
recursive function that takes the code of a city as an argument and checks if:
    1) it's the last city to be visited (the visited mask is all ones)
    and so it should update it's distance to the distance between it and the source node
    and its path to include the source node, given that it's distance hasn't been set before
    2) if not it checks what its current distance is set to:
            Nothing, therefore no update is needed for its tuple in Memo
            Just value:
                if value == -1, then its distance and path need to be calculated
                an the resulting updated Memo structure is returned where
                if value /= -1, then it's distance and path have been calculated,
                so there is no need to update Memo
-}
travelSalesRecursive :: Int -> Int -> AdjMatrix -> Memo -> Int -> Int -> Memo
travelSalesRecursive src total dists memo currentCity visitedMask =
    --  visitedMask == fullMask = memo -- !! MISSING UPDATING MEMO[CURRENT] += dist  -- all cities are visited -> return distance between current city and first city
    -- set dist in MEMO to d(c,beggining)
    -- distInMemo == Nothing = memodist is set in memo, no calculations neeeded
    let fullMask = ( Data.Bits.shiftL 1 (total+1)) - 1 -- FALTA TER EM CONTA Q CITIES N COMEÇA NO 0, COMEÇA EM 1 -> 1110 all cities /= 1111
        storedValues = memo Data.Array.!(currentCity, visitedMask)
        distInMemo = fst storedValues
        neigs = getNeigUnvisitedCities total currentCity dists visitedMask
        pathTuple = memo Data.Array.!(currentCity,visitedMask)
        d = fst pathTuple
        n = snd pathTuple
        memoWithNeigDists = exploreNeigsRecursive src neigs total dists memo visitedMask
    in if Data.Bits.setBit visitedMask 0 == fullMask
       then (if (d == dists Data.Array.!(src,currentCity)) then memo else memo Data.Array.// [((currentCity,visitedMask), (dists Data.Array.!(src,currentCity) ,n ++ [src]))]) 
       else case distInMemo of
            Just dist ->
                if dist == -1 then minimizeDistance dists memoWithNeigDists neigs currentCity visitedMask
                else memo
            Nothing -> memo


-- auxiliar function to turn the Int paths into Paths
-- used to return the cycle in travelSales
convertPathTSP :: CityMap -> [Int] -> Path
convertPathTSP cityMap [] = []
convertPathTSP cityMap p = getNameFromCode cityMap (last p) : [name | code <- p, let name = getNameFromCode cityMap code]


-- sets up data structures
-- calls travelSalesRecursive to get a Memo structure
-- uses Memo structure to get the wanted path
travelSales :: RoadMap -> Path
travelSales [] = []
travelSales rmap = convertPathTSP cityMap path
    where src = 1
          citiesList = cities rmap
          dists = convertRMapToMatrix rmap 
          total = length citiesList
          fullMask = ( Data.Bits.shiftL 1 (total+1)) - 1
          memo = Data.Array.array ((1, 0), (total, fullMask)) [((c, v), (Just (-1),[])) | c <- [1..total], v <- [0..fullMask]]
          visitedMask =  2--Data.Bits.setBit 0 0
          resultMemo = travelSalesRecursive src total dists memo src visitedMask
          cityMap = nameToCode citiesList
          path = snd (resultMemo Data.Array.!(src, 2 ))


tspBruteForce :: RoadMap -> Path
tspBruteForce = undefined -- only for groups of 3 people; groups of 2 people: do not edit this function

-- Some graphs to test your work
gTest1 :: RoadMap
gTest1 = [("7","6",1),("8","2",2),("6","5",2),("0","1",4),("2","5",4),("8","6",6),("2","3",7),("7","8",7),("0","7",8),("1","2",8),("3","4",9),("5","4",10),("1","7",11),("3","5",14)]

gTest2 :: RoadMap
gTest2 = [("0","1",10),("0","2",15),("0","3",20),("1","2",35),("1","3",25),("2","3",30)]

gTest3 :: RoadMap -- unconnected graph
gTest3 = [("0","1",4),("2","3",2)]

gTest4 :: RoadMap
gTest4 = [("0","1",4),("1","2",2), ("2","0",2)]

gTest5 :: RoadMap
gTest5 = [("0","1",4),("1","2",2), ("1","3",8),("2","0",2),("0","3",4)]

gTest6 :: RoadMap
gTest6 = [("1","0",4),("1","2",2), ("2","3",8),("2","4",2),("5","3",4),("4","5",1)]

gTest7 :: RoadMap
gTest7 = [("0","1",5),("1","2",10), ("2","3",8),("2","4",12),("2","0",4),("4","3", 10)]

gTest8 :: RoadMap
gTest8 = [("0","1",4)]

gTest9 :: RoadMap
gTest9 = [("0","1",4),("1","2",4),("2","3",6),("3","4",4),("4","5",4),("5","0",4),("0","6",5),("1","6",5),("2","6",5),("3","6",5),("4","6",5),("5","6",5)]


adjMatrix' :: AdjMatrix
adjMatrix' =  Data.Array.array ((1,1), (3,3))
    [ ((1,1), Nothing), ((1,2), Just 5), ((1,3), Nothing)
    , ((2,1), Nothing), ((2,2), Nothing), ((2,3), Just 3)
    , ((3,1), Nothing), ((3,2), Nothing), ((3,3), Nothing)
    ]
adjMatrix'' :: AdjMatrix
adjMatrix'' =  Data.Array.array ((1,1), (3,3))
    [ ((1,1), Nothing), ((1,2), Just 5), ((1,3), Nothing)
    , ((2,1), Just 5), ((2,2), Nothing), ((2,3), Just 3)
    , ((3,1), Nothing), ((3,2), Just 3), ((3,3), Nothing)
    ]
