import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import rememo/memo
import simplifile

pub type Device {
  Device(name: String, outputs: List(String))
}

fn process_line(line: String) -> Device {
  // Example line: "DeviceA: output1, output2, output3"
  case string.split_once(line, ":") {
    Ok(#(name, outs)) ->
      Device(
        name,
        outs
          |> string.trim()
          |> string.split(on: " ")
          |> list.map(string.trim),
      )
    Error(Nil) -> panic as "Invalid line format"
  }
}

fn paths_to(
  name: String,
  finish: String,
  predecessors: List(String),
  lookup: Dict(String, Device),
  cache,
) -> Int {
  use <- memo.memoize(cache, name)

  case name {
    name if name == finish -> 1
    "out" -> 0
    _ ->
      case dict.get(lookup, name) {
        Ok(node) ->
          node.outputs
          |> list.filter(fn(next_name) {
            !list.contains(predecessors, next_name)
          })
          |> list.fold(0, fn(acc, next_name) {
            acc
            + paths_to(next_name, finish, [name, ..predecessors], lookup, cache)
          })
        Error(_) -> 0
      }
  }
}

fn star1(lookup: Dict(String, Device)) -> Int {
  use cache <- memo.create()
  paths_to("you", "out", [], lookup, cache)
}

fn star2(lookup: Dict(String, Device)) -> Int {
  use cache1 <- memo.create()
  use cache2 <- memo.create()
  use cache3 <- memo.create()
  use cache4 <- memo.create()
  use cache5 <- memo.create()
  use cache6 <- memo.create()

  // svr -> Dac -> Fft -> out
  let svr_to_dac = paths_to("svr", "dac", [], lookup, cache1)
  let dac_to_fft = paths_to("dac", "fft", [], lookup, cache2)
  let fft_to_out = paths_to("fft", "out", [], lookup, cache3)

  // svr -> Fft -> dac -> out
  let svr_to_fft = paths_to("svr", "fft", [], lookup, cache4)
  let fft_to_dac = paths_to("fft", "dac", [], lookup, cache5)
  let dac_to_out = paths_to("dac", "out", [], lookup, cache6)

  svr_to_fft * fft_to_dac * dac_to_out + svr_to_dac * dac_to_fft * fft_to_out
}

pub fn main() -> Nil {
  let filepath = "resources/input.txt"
  // let filepath = "resources/test1.txt"
  // let filepath = "resources/test2.txt"

  let result = simplifile.read(filepath)

  let devices: List(Device) = case result {
    Ok(file_content) ->
      file_content
      |> string.split(on: "\n")
      |> list.map(process_line)
    Error(_) -> panic as "Failed to read file"
  }

  let lookup =
    list.fold(devices, dict.new(), fn(acc, device) {
      acc |> dict.insert(device.name, device)
    })

  let result1 = star1(lookup)
  io.println("Star 1 Result: " <> int.to_string(result1))

  let result2 = star2(lookup)
  io.println("Star 2 Result: " <> int.to_string(result2))
}
