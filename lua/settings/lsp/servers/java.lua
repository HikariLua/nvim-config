local lombok_jar = vim.fn.stdpath("data") .. "/mason/share/jdtls/lombok.jar"

if vim.fn.filereadable(lombok_jar) == 1 then
  local lombok_argument = "-javaagent:" .. lombok_jar
  local existing_jvm_arguments = vim.env.JDTLS_JVM_ARGS or ""

  if not existing_jvm_arguments:find(lombok_argument, 1, true) then
    vim.env.JDTLS_JVM_ARGS = table.concat(
      vim.tbl_filter(function(argument)
        return argument ~= ""
      end, { existing_jvm_arguments, lombok_argument }),
      " "
    )
  end
end

return {
  jdtls = {},
}
