import System.Environment (getArgs)
import Data.List (elemIndex)

waypoints :: String
waypoints = "roygbv"

-- Solution 1
waypointIndex :: Char -> Int
waypointIndex c = case elemIndex c waypoints of
  Just i  -> i
  Nothing -> error $ "Invalid waypoint: " ++ [c]

waypointDistance :: Char -> Char -> Int
waypointDistance c1 c2 = mod (waypointIndex c2 - waypointIndex c1 - 1) 6 + 1

distance :: Char -> String -> Int
distance c [] = 0
distance c (w:ws) = waypointDistance c w + distance w ws

-- Solution 2
waypointCount :: String -> Char -> Int
waypointCount s c = length (filter (== c) s)

waypointCounts :: String -> [Int]
waypointCounts input = map (waypointCount input) waypoints

longestDistance' :: [Int] -> Int
longestDistance' [] = 0
longestDistance' (wc:wcs) = case span (== 0) wcs of
  -- [wc 0 ... 0]
  (_, [])       -> wc * 6
  -- [wc zeros y ys]
  (zeros, y:ys) -> wc * 6 + (5 - length zeros) + longestDistance' ((y - 1) : ys)

optimalOrder :: [Int] -> [Int]
optimalOrder (x:xs) = x : (reverse xs)

longestDistance :: String -> Int
longestDistance input = longestDistance' (optimalOrder (waypointCounts input))

main :: IO ()
main = do
  [path] <- getArgs
  input <- readFile path
  
  let s1 = distance 'r' input
  putStrLn ("Solution 1: " ++ show s1)
  
  let s2 = longestDistance input
  putStrLn ("Solution 2: " ++ show s2)