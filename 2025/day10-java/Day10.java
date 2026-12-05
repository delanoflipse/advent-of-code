package nl.dflipse;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.Collections;
import java.util.LinkedList;
import java.util.PriorityQueue;
import java.util.List;
import java.util.Queue;
import java.util.Arrays;
import java.util.Set;
import java.io.File;
import java.net.URL;
import java.nio.file.Files;

import com.google.ortools.Loader;
import com.google.ortools.linearsolver.MPConstraint;
import com.google.ortools.linearsolver.MPObjective;
import com.google.ortools.linearsolver.MPSolver;
import com.google.ortools.linearsolver.MPVariable;

public class Day10 {

    public static List<String> getFileLines(String filePath) {
        try {
            return Files.readAllLines(java.nio.file.Paths.get(filePath));
        } catch (java.io.IOException e) {
            throw new RuntimeException("Failed to read file: " + filePath, e);
        }
    }

    public static void main(String[] args) {
        File resource = new File("./resources/input.txt");
        List<String> lines = getFileLines(resource.getAbsolutePath());
        List<Machine> machines = lines.stream().map(Machine::new).toList();

        Star1 star1 = new Star1(machines);
        star1.solve();

        Star2 star2 = new Star2(machines);
        star2.solve();
    }

    public static class Machine {
        public final int target;
        public final List<Integer> buttonBitmasks;
        public final List<List<Integer>> buttonVectors;
        public List<Integer> outputs;

        public Machine(String line) {
            List<String> parts = List.of(line.split(" "));
            int vecLength = parts.get(0).length() - 2;
            this.target = parseTarget(parts.get(0));
            this.buttonBitmasks = new ArrayList<>();
            this.buttonVectors = new ArrayList<>();            


            for (int i = 1; i < parts.size(); i++) {
                String part = parts.get(i);
                if (part.startsWith("(")) {
                    this.buttonBitmasks.add(parseButton(part));
                    this.buttonVectors.add(parseButtonVector(part, vecLength));
                } else {
                    this.outputs = parseOutputs(part);
                }
            }
        }

        private int parseTarget(String part) {
            // [..##] -> ..##
            String stripped = part.substring(1, part.length() - 1);
            // Turn it into a binary string ..## -> 0011
            String binary = stripped.replace("#", "1").replace(".", "0");
            String reversed = new StringBuilder(binary).reverse().toString();
            return Integer.parseInt(reversed, 2);
        }

        private Integer parseButton(String part) {
            // (a,b,c) -> a,b,c
            String stripped = part.substring(1, part.length() - 1);
            List<String> digits = List.of(stripped.split(","));

            // convert to bitmask
            int value = 0;
            for (String digit : digits) {
                int d = Integer.parseInt(digit);
                value |= 1 << d;
            }

            return value;
        }

        private List<Integer> parseButtonVector(String part, int vecLength) {
            // (1,2), 4 -> [0, 1, 1, 0]
            String stripped = part.substring(1, part.length() - 1);
            List<String> digits = List.of(stripped.split(","));

            List<Integer> vector = new ArrayList<>(Collections.nCopies(vecLength, 0));
            for (String digit : digits) {
                int d = Integer.parseInt(digit);
                vector.set(d, 1);
            }

            return vector;
        }

        private List<Integer> parseOutputs(String part) {
            // "{1,2,3}" -> [1, 2, 3]
            String stripped = part.substring(1, part.length() - 1);
            List<Integer> outputs = new ArrayList<>();

            for (String s : stripped.split(",")) {
                outputs.add(Integer.parseInt(s));
            }

            return outputs;
        }
    }

    public static class Star1 {
        private final List<Machine> machines;

        public Star1(List<Machine> machines) {
            this.machines = machines;
        }

        private int xorReduce(List<Integer> a) {
            return a.stream().reduce(0, (acc, x) -> acc ^ x);
        }

        private int solveMachine(Machine machine) {
            Set<List<Integer>> seen = new HashSet<>();
            Queue<List<Integer>> combinations = new LinkedList<>();

            List<Integer> feasibleButtons = machine.buttonBitmasks.stream()
                    .toList();

            for (int i = 0; i < feasibleButtons.size(); i++) {
                combinations.add(List.of(i));
            }

            while (!combinations.isEmpty()) {
                List<Integer> combination = combinations.remove();
                seen.add(combination);

                int maxIndex = combination.get(combination.size() - 1);
                int xorResult = xorReduce(
                        combination.stream().map(feasibleButtons::get).toList());

                if (xorResult == machine.target) {
                    return combination.size();
                }

                for (int i = maxIndex + 1; i < feasibleButtons.size(); i++) {
                    List<Integer> newCombination = new ArrayList<>(combination);
                    newCombination.add(i);
                    if (!seen.contains(newCombination)) {
                        combinations.add(newCombination);
                    }
                }
            }

            System.out.println("No solution found for machine: " + machine);
            return 0;
        }

        public void solve() {
            Long sum = 0L;

            for (Machine machine : machines) {
                int result = solveMachine(machine);
                sum += result;
            }

            System.out.println("Star 1: " + sum);
        }
    }

    public static class Star2 {
        private final List<Machine> machines;
        private final double infinity = Double.POSITIVE_INFINITY;

        public Star2(List<Machine> machines) {
            this.machines = machines;
            Loader.loadNativeLibraries();
        }

        private long solveMachine(Machine machine) {
            MPSolver solver = MPSolver.createSolver("SCIP");
            MPObjective objective = solver.objective();

            List<MPVariable> vars = new ArrayList<>();
            for (int i = 0; i < machine.buttonVectors.size(); i++) {
                MPVariable var = solver.makeIntVar(0.0, infinity, "x" + i);
                vars.add(var);
                objective.setCoefficient(var, 1);
            }

            for (int register = 0; register < machine.outputs.size(); register++) {
                int desiredOutput = machine.outputs.get(register);
                MPConstraint constraint = solver.makeConstraint(desiredOutput, desiredOutput, "c" + register);
                
                for (int i = 0; i < machine.buttonVectors.size(); i++) {
                    constraint.setCoefficient(vars.get(i), machine.buttonVectors.get(i).get(register));
                }
            }

            objective.setMinimization();

            final MPSolver.ResultStatus resultStatus = solver.solve();

            if (resultStatus != MPSolver.ResultStatus.OPTIMAL) {
                System.out.println("No optimal solution found for machine: " + machine);
                return 0;
            }

            return (long) Math.round(objective.value());
        }

        public void solve() {
            Long sum = 0L;

            for (Machine machine : machines) {
                long result = solveMachine(machine);
                sum += result;
            }

            System.out.println("Star 2: " + sum);
        }
    }
}
