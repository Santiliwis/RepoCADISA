export type Availability = "available" | "unavailable";

export interface SystemStatus {
  api: Availability;
  database: Availability;
  checkedAtUtc: string;
}

export type SystemStatusResult =
  | { state: "loaded"; value: SystemStatus }
  | { state: "error" };
