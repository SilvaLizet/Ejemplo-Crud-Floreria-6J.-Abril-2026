import 'dart:io';

/// Agente interactivo para automatizar el envío de repositorios a GitHub.
/// Creado por Antigravity para el proyecto Floral.

void main() async {
  // Limpiar terminal (opcional, dependiendo del OS)
  // print('\x1B[2J\x1B[0;0H');

  print('\x1B[32m' + '=' * 50);
  print('   AGENTE INTERACTIVO DE DESPLIEGUE GITHUB (DART)');
  print('=' * 50 + '\x1B[0m');

  // 1. Preguntar por el link del repositorio
  stdout.write('\x1B[33m 1. Ingrese el link del nuevo repositorio de GitHub: \x1B[0m');
  String? repoUrl = stdin.readLineSync()?.trim();

  if (repoUrl == null || repoUrl.isEmpty) {
    _printError('El link del repositorio es obligatorio.');
    return;
  }

  // 2. Preguntar por el mensaje del commit
  stdout.write('\x1B[33m 2. Ingrese el mensaje para el commit: \x1B[0m');
  String? commitMessage = stdin.readLineSync()?.trim();

  if (commitMessage == null || commitMessage.isEmpty) {
    _printError('El mensaje del commit es obligatorio.');
    return;
  }

  // 3. Preguntar por el nombre de la rama (default: main)
  stdout.write('\x1B[33m 3. Ingrese el nombre de la rama (Presione ENTER para "main"): \x1B[0m');
  String? branch = stdin.readLineSync()?.trim();
  if (branch == null || branch.isEmpty) {
    branch = 'main';
  }

  print('\n\x1B[36m🚀 Iniciando proceso de envío...\x1B[0m');

  try {
    // Verificar si git está inicializado
    bool isGitInitialized = await Directory('.git').exists();
    if (!isGitInitialized) {
      print('📝 Inicializando repositorio Git...');
      await _runCommand('git', ['init']);
    }

    // git add .
    print('📂 Agregando archivos...');
    await _runCommand('git', ['add', '.']);

    // git commit
    print('💾 Realizando commit...');
    await _runCommand('git', ['commit', '-m', commitMessage]);

    // git branch -M
    print('🌿 Configurando rama "$branch"...');
    await _runCommand('git', ['branch', '-M', branch]);

    // Configurar el remoto origin
    print('🔗 Vinculando repositorio remoto...');
    var remoteCheck = await Process.run('git', ['remote', 'get-url', 'origin']);
    if (remoteCheck.exitCode == 0) {
      // Si ya existe, lo actualizamos
      await _runCommand('git', ['remote', 'set-url', 'origin', repoUrl]);
    } else {
      // Si no existe, lo añadimos
      await _runCommand('git', ['remote', 'add', 'origin', repoUrl]);
    }

    // git push
    print('📤 Subiendo cambios a GitHub en la rama "$branch"...');
    print('\x1B[90m(Es posible que se soliciten credenciales en una ventana emergente o en la terminal)\x1B[0m');
    
    var pushResult = await _runCommand('git', ['push', '-u', 'origin', branch]);

    if (pushResult == 0) {
      print('\n\x1B[32m✅ ¡Éxito! El repositorio se ha enviado correctamente a GitHub.\x1B[0m');
      print('\x1B[32m🔗 Repo: $repoUrl\x1B[0m\n');
    } else {
      _printError('El comando "git push" falló. Revisa si el repositorio existe y tienes permisos.');
    }

  } catch (e) {
    _printError('Ocurrió un error inesperado: $e');
  }
}

/// Ejecuta un comando de proceso y devuelve el código de salida.
Future<int> _runCommand(String command, List<String> args) async {
  var result = await Process.run(command, args);
  
  if (result.exitCode != 0) {
    // Ignorar error de commit si no hay nada que agregar (ya se hizo check de add .)
    if (result.stderr.toString().contains('nothing to commit, working tree clean')) {
      print('\x1B[34mℹ️ No hay cambios pendientes para el commit.\x1B[0m');
      return 0;
    }
    
    if (result.stderr.toString().isNotEmpty) {
      stderr.write('\x1B[31m[GIT ERROR] ${result.stderr}\x1B[0m');
    }
  } else {
    if (result.stdout.toString().isNotEmpty) {
      // stdout.write(result.stdout); // Opcional: mostrar salida de git
    }
  }
  
  return result.exitCode;
}

void _printError(String msg) {
  print('\n\x1B[31m❌ ERROR: $msg\x1B[0m\n');
}
