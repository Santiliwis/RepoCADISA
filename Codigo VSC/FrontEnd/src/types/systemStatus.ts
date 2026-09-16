export type Availability = "available" | "unavailable";

export interface SystemStatus {
  api: Availability;
  database: Availability;
  checkedAtUtc: string;
}

export type SystemStatusState =
  | { state: "loading" }
  | { state: "loaded"; value: SystemStatus }
  | { state: "error" };
