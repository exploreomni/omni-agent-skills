# AI Credits

Read and manage AI credit controls and usage (entity-group commands and usage reads require CLI ≥ 1.1.2). User-group commands require CLI ≥ 1.7.0. Org-level controls require the AI-admin permission; per-user controls and usage require manage-user-attributes; entity-group and user-group controls and usage require add/remove-users. Per-user, per-entity-group and per-user-group limits are also behind instance feature flags.

```bash
# Org-level credit controls
omni ai credit-controls-get
omni ai credit-controls-update --body '{ ... }'   # run with --schema for the body shape

# Per-user, per-entity-group and per-user-group limits
omni ai credit-controls-users-list
omni ai credit-controls-users-update --body '{ ... }'
omni ai credit-controls-entity-groups-list
omni ai credit-controls-entity-groups-update --body '{ ... }'
omni ai credit-controls-user-groups-list
omni ai credit-controls-user-groups-update --body '{ "userGroups": [{ "userGroupId": "<groupId>", "creditLimit": 50 }] }'

# Usage for the current billing period, or an earlier month with "period": "YYYY-MM"
# (reads work even when controls editing is disabled)
omni ai credit-usage-users-read --body '{ "userIds": ["<membershipId>"] }'
omni ai credit-usage-entity-groups-read --body '{ ... }'
omni ai credit-usage-user-groups-read --body '{ "userGroupIds": ["<groupId>"] }'
```

> **Gotcha**: `credit-usage-users-read` takes **membership ids** (the user's membership in this organization), not base user ids — an unknown id 404s the whole request, naming the offending id. At most 1000 ids per request, no duplicates; users with no usage report 0.

> **User-group limits apply per member, not to the group's total.** A member of several groups gets the highest group cap; a per-user or per-entity-group limit beats any group cap; the org's `userDefaultCredits` still applies alongside a group cap, and the lower of the two wins. In an update, each entry takes either `creditLimit` (`null` = unlimited, which is still an override) or `useDefaultLimit: true` to fall back to `userGroupDefaultCredits`. The whole update is one transaction, so an unknown `userGroupId` 404s and nothing changes. `userGroupId` is the short SCIM group id, not a UUID. A group's usage is the sum of its *current* members' usage, so past months reflect today's membership and totals across groups can exceed the org total.
