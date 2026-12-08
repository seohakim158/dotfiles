vim.o.background = "dark"

local W = "#ffffff"
local W2 = "#c8c8c8"
local D1 = "#1e1e1e"
local D2 = "#333333"
local D3 = "#4a4a4a"

local groups = {
  Normal = { fg = W }, NormalNC = { fg = W }, NormalFloat = { fg = W },
  FloatBorder = { fg = W }, FloatTitle = { fg = W, bold = true },
  SignColumn = {}, FoldColumn = { fg = W2 }, EndOfBuffer = { fg = D3 },
  WinSeparator = { fg = D3 }, MsgArea = { fg = W }, WinBar = { fg = W }, WinBarNC = { fg = W2 },

  LineNr = { fg = W2 }, LineNrAbove = { fg = W2 }, LineNrBelow = { fg = W2 },
  CursorLineNr = { fg = W, bold = true }, CursorLine = { bg = D2 },
  ColorColumn = { bg = D2 },

  Visual = { bg = D3 }, Search = { fg = W, bg = D3, underline = true },
  CurSearch = { fg = W, bg = D3, bold = true, underline = true },
  IncSearch = { fg = W, bg = D3, bold = true, underline = true },
  MatchParen = { fg = W, bold = true, underline = true },

  Pmenu = { fg = W, bg = D1 }, PmenuSel = { fg = W, bg = D3, bold = true },
  PmenuSbar = { bg = D2 }, PmenuThumb = { bg = W2 },
  StatusLine = { fg = W }, StatusLineNC = { fg = W2 },
  TabLine = { fg = W2 }, TabLineSel = { fg = W, bold = true }, TabLineFill = {},
  Title = { fg = W, bold = true }, Directory = { fg = W },
  ModeMsg = { fg = W, bold = true }, MoreMsg = { fg = W }, Question = { fg = W },
  ErrorMsg = { fg = W, bold = true, underline = true }, WarningMsg = { fg = W, bold = true },
  NonText = { fg = D3 }, SpecialKey = { fg = D3 }, Folded = { fg = W2 },
  WildMenu = { fg = W, bg = D3 },

  GitSignsAdd = { fg = W }, GitSignsChange = { fg = W }, GitSignsDelete = { fg = W },
  GitSignsTopdelete = { fg = W }, GitSignsChangedelete = { fg = W }, GitSignsUntracked = { fg = W2 },

  NvimTreeNormal = { fg = W }, NvimTreeNormalNC = { fg = W },
  NvimTreeFolderName = { fg = W }, NvimTreeOpenedFolderName = { fg = W, bold = true },
  NvimTreeRootFolder = { fg = W, bold = true }, NvimTreeIndentMarker = { fg = D3 },
  NvimTreeFolderArrowClosed = { fg = W2 }, NvimTreeFolderArrowOpen = { fg = W2 },
  NvimTreeSpecialFile = { fg = W }, NvimTreeExecFile = { fg = W }, NvimTreeSymlink = { fg = W },
  NvimTreeCursorLine = { bg = D2 }, NvimTreeWinSeparator = { fg = D3 },

  TelescopeNormal = { fg = W }, TelescopeBorder = { fg = W }, TelescopeTitle = { fg = W, bold = true },
  TelescopePromptNormal = { fg = W }, TelescopePromptBorder = { fg = W },
  TelescopePromptPrefix = { fg = W }, TelescopePromptCounter = { fg = W2 },
  TelescopeSelection = { fg = W, bg = D2, bold = true }, TelescopeSelectionCaret = { fg = W, bg = D2 },
  TelescopeMatching = { fg = W, bold = true, underline = true },
  TelescopeResultsNormal = { fg = W }, TelescopePreviewNormal = { fg = W },

  WhichKey = { fg = W, bold = true }, WhichKeyGroup = { fg = W, bold = true },
  WhichKeyDesc = { fg = W }, WhichKeySeparator = { fg = W2 }, WhichKeyNormal = { fg = W },
  WhichKeyBorder = { fg = W }, WhichKeyValue = { fg = W2 }, WhichKeyTitle = { fg = W, bold = true },

  SnacksDashboardNormal = { fg = W }, SnacksDashboardHeader = { fg = W, bold = true },
  SnacksDashboardKey = { fg = W, bold = true }, SnacksDashboardDesc = { fg = W },
  SnacksDashboardIcon = { fg = W }, SnacksDashboardTitle = { fg = W, bold = true },
  SnacksDashboardFile = { fg = W }, SnacksDashboardDir = { fg = W2 },
  SnacksDashboardFooter = { fg = W2 }, SnacksDashboardSpecial = { fg = W },

  IblIndent = { fg = D3 }, IblScope = { fg = W2 },

  LazyNormal = { fg = W }, LazyButton = { fg = W, bg = D2 }, LazyButtonActive = { fg = W, bg = D3, bold = true },
  LazyH1 = { fg = W, bg = D3, bold = true }, LazyH2 = { fg = W, bold = true },
  LazyCommit = { fg = W2 }, LazyReasonPlugin = { fg = W }, LazySpecial = { fg = W },
  MasonNormal = { fg = W }, MasonHeader = { fg = W, bg = D3, bold = true },
  MasonHighlight = { fg = W, bold = true }, MasonHighlightBlock = { fg = W, bg = D3 },
  MasonHighlightBlockBold = { fg = W, bg = D3, bold = true }, MasonMuted = { fg = W2 },

  Cursor = { fg = "#000000", bg = W }, lCursor = { fg = "#000000", bg = W },
  CursorIM = { fg = "#000000", bg = W }, TermCursor = { fg = "#000000", bg = W },

  LspReferenceText = { bg = D2 }, LspReferenceRead = { bg = D2 }, LspReferenceWrite = { bg = D2, underline = true },

  FlashLabel = { fg = W, bg = "#5f5f5f", bold = true, underline = true },
  FlashMatch = { fg = W, bg = D3 }, FlashCurrent = { fg = W, bg = D3, bold = true },
  FlashBackdrop = { fg = "#808080" },

  BlinkCmpMenu = { fg = W, bg = D1 }, BlinkCmpMenuBorder = { fg = W, bg = D1 },
  BlinkCmpMenuSelection = { fg = W, bg = D3, bold = true },
  BlinkCmpLabel = { fg = W }, BlinkCmpLabelMatch = { fg = W, bold = true, underline = true },
  BlinkCmpLabelDescription = { fg = W2 }, BlinkCmpLabelDetail = { fg = W2 },
  BlinkCmpKind = { fg = W2 }, BlinkCmpSource = { fg = W2 }, BlinkCmpGhostText = { fg = W2 },
  BlinkCmpDoc = { fg = W, bg = D1 }, BlinkCmpDocBorder = { fg = W, bg = D1 },
  BlinkCmpSignatureHelp = { fg = W, bg = D1 }, BlinkCmpSignatureHelpBorder = { fg = W, bg = D1 },
  BlinkCmpScrollBarThumb = { bg = W2 },

  TroubleNormal = { fg = W }, TroubleNormalNC = { fg = W }, TroubleText = { fg = W },
  TroubleCount = { fg = W, bold = true }, TroubleIndent = { fg = D3 },
  OilDir = { fg = W, bold = true }, OilFile = { fg = W }, OilLink = { fg = W },
}

local function apply()
  for name, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, name, spec)
  end
end

local group = vim.api.nvim_create_augroup("user_theme", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = apply })
vim.api.nvim_create_autocmd("User", { group = group, pattern = { "VeryLazy", "LazyDone" }, callback = apply })

vim.cmd.colorscheme("default")
