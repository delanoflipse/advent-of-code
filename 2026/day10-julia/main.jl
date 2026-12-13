# Usage: ./run.sh [input-file]  (defaults to input.txt)
using DataStructures

const Directions = (
    CartesianIndex(-1, 0), # up
    CartesianIndex(0, 1),  # right
    CartesianIndex(1, 0),  # down
    CartesianIndex(0, -1), # left
)

const isShelterTile = ==('S')
const isBlockedTile = ==('#')
const isRobotTile = ==('@')

isReachable(grid, position) = checkbounds(Bool, grid, position) && !isBlockedTile(grid[position])
isShelter(grid, position) = isShelterTile(grid[position])

function dijkstra(grid, start)
    distanceOf = Dict{CartesianIndex{2},Int}(start => 0)
    priorityQueue = PriorityQueue{CartesianIndex{2},Int}()
    priorityQueue[start] = 0

    while !isempty(priorityQueue)
        current, cost = popfirst!(priorityQueue)

        # At shelter
        isShelter(grid, current) && return cost

        cost > get(distanceOf, current, typemax(Int)) && continue

        for direction in Directions
            nextPosition = current + direction
            !isReachable(grid, nextPosition) && continue

            new_cost = cost + 1
            if new_cost < get(distanceOf, nextPosition, typemax(Int))
                distanceOf[nextPosition] = new_cost
                priorityQueue[nextPosition] = new_cost
            end
        end
    end

    return -1
end

# Distance from every tile to its nearest shelter, via BFS from all shelters at once
function shelterDistances(grid)
    distance = fill(typemax(Int), size(grid))
    queue = findall(==('S'), grid)
    distance[queue] .= 0

    while !isempty(queue)
        current = popfirst!(queue)
        for direction in Directions
            nextPosition = current + direction

            !isReachable(grid, nextPosition) && continue
            distance[nextPosition] != typemax(Int) && continue

            distance[nextPosition] = distance[current] + 1
            push!(queue, nextPosition)
        end
    end

    return distance
end

# Move every robot one step; blocked robots stay put.
function moveAll(grid, robots, direction)
    return map(robots) do position
        nextPosition = position + direction
        isReachable(grid, nextPosition) ? nextPosition : position
    end
end

# A* over the positions of all robots at once
function simultaneousAStar(grid, start)
    distanceToShelter = shelterDistances(grid)

    # Each move brings a robot at most one step closer, so the furthest robot is a lower bound
    estimate(robots) = maximum(p -> distanceToShelter[p], robots)
    allSheltered(robots) = all(p -> isShelter(grid, p), robots)

    costOf = Dict(start => 0)
    priorityQueue = PriorityQueue(start => estimate(start))

    while !isempty(priorityQueue)
        current, _ = popfirst!(priorityQueue)
        cost = costOf[current]

        allSheltered(current) && return cost

        for direction in Directions
            nextState = moveAll(grid, current, direction)
            nextState == current && continue

            if cost + 1 < get(costOf, nextState, typemax(Int))
                costOf[nextState] = cost + 1
                priorityQueue[nextState] = cost + 1 + estimate(nextState)
            end
        end
    end

    return -1
end

function main()
    path = length(ARGS) > 0 ? ARGS[1] : "input.txt"
    lines = readlines(path)
    splits = [0; findall(isempty, lines); length(lines) + 1]

    individual_grid_costs = []
    simultaneous_grid_costs = []

    for i in 1:(length(splits)-1)
        block = view(lines, (splits[i]+1):(splits[i+1]-1))
        isempty(block) && continue

        grid = stack(block; dims=1)
        robot_coords = findall(isRobotTile, grid)

        push!(individual_grid_costs, sum(robot -> dijkstra(grid, robot), robot_coords))
        push!(simultaneous_grid_costs, simultaneousAStar(grid, robot_coords))
    end

    println("solution1: ", prod(individual_grid_costs))
    println("solution2: ", prod(simultaneous_grid_costs))
end

main()