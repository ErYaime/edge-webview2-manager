# 🛡️ Asistente de Gestión de Microsoft Edge y WebView2

Un script robusto en PowerShell diseñado para administrar, desinstalar, limpiar y reinstalar Microsoft Edge y WebView2 en sistemas Windows. Creado con un enfoque en la eficiencia, la limpieza profunda del sistema y la facilidad de uso.

## ✨ Características Principales

* **Autoelevación de Privilegios:** El script detecta si se está ejecutando como administrador; de no ser así, se autoeleva automáticamente para evitar interrupciones.
* **Interfaz Bilingüe:** Soporte completo para Español e Inglés mediante un sistema de selección inicial.
* **Desinstalación Profunda:** Localiza y ejecuta los instaladores originales de Edge y WebView2 con parámetros de desinstalación forzada a nivel de sistema.
* **Erradicación de Rastros:** * Detiene y elimina servicios en segundo plano (`edgeupdate`).
  * Elimina tareas programadas relacionadas.
  * Borra carpetas residuales en `Program Files (x86)`.
  * Limpia las claves de registro (`HKLM:\SOFTWARE\Microsoft\EdgeUpdate`) para prevenir reinstalaciones silenciosas "fantasma" por parte de Windows.
* **Reinstalación Integrada:** Permite reinstalar Microsoft Edge y/o WebView2 de forma limpia utilizando el gestor de paquetes de Windows (`winget`).
* **Control de Reinicio:** Sistema de reinicio opcional integrado al finalizar las tareas para aplicar los cambios de forma segura.

## ⚙️ Requisitos

* Sistema Operativo: Windows 10 / Windows 11.
* PowerShell 5.1 o superior.
* `winget` instalado (solo necesario si se utiliza la opción de reinstalación).

## 🚀 Instrucciones de Uso

1. Descargue el archivo `Gestion_Edge_WebView2.ps1` (o clone este repositorio).
2. Haga clic derecho sobre el archivo y seleccione **Ejecutar con PowerShell**.
   * *Alternativamente, ábralo desde una consola de PowerShell.*
3. Acepte la solicitud de permisos de Administrador (UAC) si el sistema se lo requiere.
4. Siga las instrucciones en pantalla:
   * Seleccione el idioma (1 para Español, 2 para Inglés).
   * Elija si desea desinstalar, limpiar el sistema o reinstalar los componentes.
5. Al finalizar, decida si desea reiniciar su equipo en ese momento.

## ⚠️ Advertencia Importante

**Microsoft Edge WebView2** es un componente crítico utilizado por muchas aplicaciones modernas de Windows (incluyendo widgets, aplicaciones de Office y software de terceros) para renderizar contenido web. Desinstalar WebView2 puede causar inestabilidad o mal funcionamiento en dichas aplicaciones. Utilice esta herramienta con precaución y conocimiento. Si experimenta problemas tras la desinstalación, utilice la opción "Reinstalar" del propio script.

## 📄 Licencia

Este proyecto se distribuye bajo la licencia MIT. Eres libre de utilizarlo, modificarlo y distribuirlo.