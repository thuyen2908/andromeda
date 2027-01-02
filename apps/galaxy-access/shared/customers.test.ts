import { expect, test, vi } from "vitest";

import { deleteMatchingCustomer } from "./customers.ts";

const listUrl = "https://example.test/customer/get-pagination";
const name = "Appt000000000000";
const phone = "0001234567";
const customer = { id: "booking-id", firstName: name, cellPhone: "(000) 123-4567" };
type Post = Parameters<typeof deleteMatchingCustomer>[0];

const reply = (data: unknown) => ({ ok: () => true, json: async () => data });
const list = (...customers: (typeof customer)[]) =>
  reply({ result: true, total: customers.length, dataSource: customers });

test("deletes the exact booking customer and verifies it is gone", async () => {
  const other = { ...customer, id: "other-id", firstName: "Other" };
  const post = vi
    .fn<Post>()
    .mockResolvedValueOnce(list(other, customer))
    .mockResolvedValueOnce(reply({ result: true }))
    .mockResolvedValueOnce(list(other));
  await deleteMatchingCustomer(post, listUrl, "test-authorization", name, phone);
  expect(post).toHaveBeenNthCalledWith(2, "https://example.test/customer/delete/booking-id", {
    headers: { authorization: "test-authorization" },
  });
  expect(post.mock.calls[2]).toEqual(post.mock.calls[0]);
});

test("does not delete anything if the booking customer was never saved", async () => {
  const post = vi.fn<Post>().mockResolvedValueOnce(list());
  await deleteMatchingCustomer(post, listUrl, "test-authorization", name, phone);
  expect(post).toHaveBeenCalledTimes(1);
});

test("does not delete anything if the match is ambiguous", async () => {
  const post = vi.fn<Post>().mockResolvedValueOnce(list(customer, { ...customer, id: "duplicate" }));
  await expect(deleteMatchingCustomer(post, listUrl, "test-authorization", name, phone)).rejects.toThrow(
    "The booking customer is not unique.",
  );
  expect(post).toHaveBeenCalledTimes(1);
});

test("fails if the portal still lists the customer after deletion", async () => {
  const post = vi
    .fn<Post>()
    .mockResolvedValueOnce(list(customer))
    .mockResolvedValueOnce(reply({ result: true }))
    .mockResolvedValueOnce(list(customer));
  await expect(deleteMatchingCustomer(post, listUrl, "test-authorization", name, phone)).rejects.toThrow(
    "The booking customer is still listed in the portal.",
  );
});
