local WritWorthy = _G["WritWorthy"] or {} -- defined in WritWorthy_Define.lua

-- LibItemSets fallback for when the optional LibSets is not installed.
--
-- WritWorthy reads crafted set names and trait counts through WritWorthy.LibSets()
-- (WritWorthy_Util.lua), which returns the cached WritWorthy.lib_sets, or LibSets once it
-- has finished loading its sets. Without LibSets, pre-fill that cache with a stand-in
-- exposing the few LibSets calls WritWorthy makes, backed by LibItemSets.
--
-- LibSets is in OptionalDependsOn, so if installed it is loaded before this file runs.
--
-- LibItemSets only knows set names in the client's language, so with this fallback set
-- names ignore the "force English" setting and are always shown in the client's language.

if LibSets then return end

local LIS = LibItemSets

local function GetSetName(set_id)
  local info = LIS.GetItemSetInfo(set_id)
  return info and info.setName
end

WritWorthy.lib_sets = {
  GetSetName = GetSetName,

  GetSetInfo = function(set_id)
    local info = LIS.GetItemSetInfo(set_id)
    if not info then
      return nil
    end
    return {
      -- Same name for every language key.
      setNames = setmetatable({}, { __index = function() return info.setName end }),
      traitsNeeded = info.craftTraits,
      setTypes = { isCrafted = info.craftTraits ~= nil },
    }
  end,
}
