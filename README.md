# A Neovim Plugin Template

-----------------------------------------------------------------------------------
Feature             age.nvim (Original)          pq-age.nvim (Lua CLI Wrapper)
------------------- ---------------------------- ----------------------------------
Execution           Background Rust process      Neovim integrated terminal

Passphrase          Fails (hangs waiting for     Native TTY prompt via floating
                    stdin)                       window

Post-Quantum        Requires Rust Cargo fork     Native (uses system plugins)

Dependencies        Rust / Cargo                 System `age` binary
-----------------------------------------------------------------------------------

