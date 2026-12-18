using Newtonsoft.Json;
using RevitMCPSDK.API.Interfaces;
using revit_mcp_plugin.Utils;
using System;
using System.IO;
using System.Collections.Generic;
using System.Linq;
using revit_mcp_plugin.UI;

namespace revit_mcp_plugin.Configuration
{
    public class ConfigurationManager
    {
        private readonly ILogger _logger;
        private readonly string _configPath;

        public FrameworkConfig Config { get; private set; }

        public ConfigurationManager(ILogger logger)
        {
            _logger = logger;

            // 配置文件路径
            // Configuration file path.
            _configPath = PathManager.GetCommandRegistryFilePath();
        }

        /// <summary>
        /// Si el registro de comandos no existe o está vacío, lo genera a partir de los command.json
        /// instalados, con todos los comandos habilitados. El original exigía abrir la ventana de
        /// configuración y marcarlos a mano. Se pueden desactivar luego desde esa ventana.
        /// </summary>
        private void EnsureDefaultRegistry()
        {
            try
            {
                if (File.Exists(_configPath))
                {
                    var current = JsonConvert.DeserializeObject<FrameworkConfig>(File.ReadAllText(_configPath));
                    if (current?.Commands != null && current.Commands.Count > 0) return;
                }

                var commands = new List<CommandConfig>();
                foreach (var setDir in Directory.GetDirectories(PathManager.GetCommandsDirectoryPath()))
                {
                    string jsonPath = Path.Combine(setDir, "command.json");
                    if (!File.Exists(jsonPath)) continue;
                    var set = JsonConvert.DeserializeObject<CommandJson>(File.ReadAllText(jsonPath));
                    if (set?.Commands == null) continue;

                    var years = Directory.GetDirectories(setDir)
                        .Select(Path.GetFileName).Where(n => int.TryParse(n, out _)).ToList();

                    foreach (var cmd in set.Commands)
                    {
                        string dll = string.IsNullOrEmpty(cmd.AssemblyPath) ? "RevitMCPCommandSet.dll" : cmd.AssemblyPath;
                        var supported = years.Where(y => File.Exists(Path.Combine(setDir, y, dll))).ToArray();
                        if (supported.Length == 0) continue;
                        commands.Add(new CommandConfig
                        {
                            CommandName = cmd.CommandName,
                            Description = cmd.Description,
                            AssemblyPath = Path.Combine(set.Name, "{VERSION}", dll),
                            Enabled = true,
                            SupportedRevitVersions = supported
                        });
                    }
                }

                if (commands.Count == 0) return;
                var config = new FrameworkConfig { Commands = commands };
                File.WriteAllText(_configPath, JsonConvert.SerializeObject(config, Formatting.Indented));
                _logger.Info("Registro de comandos generado ({0} comandos)\nCommand registry generated ({0} commands)", commands.Count);
            }
            catch (Exception ex)
            {
                _logger.Error("No se pudo generar el registro de comandos: {0}\nCould not generate command registry: {0}", ex.Message);
            }
        }
        /// <summary>
        /// <para>加载配置</para>
        /// <para>Load configuration from a JSON file.</para>
        /// </summary>
        public void LoadConfiguration()
        {
            EnsureDefaultRegistry();
            try
            {
                if (File.Exists(_configPath))
                {
                    string json = File.ReadAllText(_configPath);
                    Config = JsonConvert.DeserializeObject<FrameworkConfig>(json);
                    _logger.Info("已加载配置文件: {0}\nConfiguration file loaded: {0}", _configPath);
                }
                else
                {
                    _logger.Error("未找到配置文件\nNo configuration file found.");
                }
            }
            catch (Exception ex)
            {
                _logger.Error("加载配置文件失败: {0}\nFailed to load configuration file: {0}", ex.Message);
            }

            // 记录加载时间
            // Register load time.
            _lastConfigLoadTime = DateTime.Now;
        }

        ///// <summary>
        ///// <para>重新加载配置</para>
        ///  <para>Reload configuration.</para>
        ///// </summary>
        //public void RefreshConfiguration()
        //{
        //    LoadConfiguration();
        //    _logger.Info("配置已重新加载\nConfiguration has been reloaded.");
        //}

        //public bool HasConfigChanged()
        //{
        //    if (!File.Exists(_configPath))
        //        return false;

        //    DateTime lastWrite = File.GetLastWriteTime(_configPath);
        //    return lastWrite > _lastConfigLoadTime;
        //}

        private DateTime _lastConfigLoadTime;
    }
}
