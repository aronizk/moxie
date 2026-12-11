-- Make usernames case-insensitive: nobody can register "Moxie" if "moxie" already exists.
-- Login already matches with lower(); this index enforces uniqueness and keeps that lookup fast.
-- If case-only duplicates already exist, the index is skipped (with a notice) instead of
-- failing the deploy; remove the duplicates, then re-run the migration SQL by hand.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM users GROUP BY lower(username) HAVING count(*) > 1
  ) THEN
    RAISE NOTICE 'Case-only duplicate usernames exist; unique index users_username_lower_key not created.';
  ELSE
    CREATE UNIQUE INDEX IF NOT EXISTS users_username_lower_key ON users (lower(username));
  END IF;
END
$$;
