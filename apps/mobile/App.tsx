import React from 'react';
import { StatusBar, StyleSheet } from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import { Provider } from 'react-redux';
import { NavigationContainer } from '@react-navigation/native';

// Importações conforme a estrutura de projeto definida no guidelines.md
import { ThemeProvider } from './src/themes'; // Provedor do nosso Sistema de Design proprietário
import { RootNavigator } from './src/navigation'; // O navegador raiz da aplicação
import { store } from './src/store'; // A loja Redux configurada com Redux Toolkit
import { APP_PRIMARY_COLOR, APP_BACKGROUND_COLOR } from './src/config/constants'; // Constantes globais

/**
 * Componente Raiz da Aplicação Mobile PharmaGo.
 *
 * Este é o ponto de entrada principal para a aplicação React Native.
 * Ele encapsula a aplicação com os provedores de contexto essenciais:
 * - `SafeAreaProvider` para gerenciamento de áreas seguras do dispositivo.
 * - `Provider` (Redux) para gerenciamento de estado global da aplicação.
 * - `ThemeProvider` para aplicar o sistema de design proprietário e tokens de UI.
 * - `NavigationContainer` para orquestrar a navegação entre as telas.
 *
 * A estrutura inicial visa a escalabilidade, manutenibilidade e adesão às
 * melhores práticas de desenvolvimento mobile e aos requisitos de conformidade do PharmaGo.
 *
 * @senior_software_engineer
 * @project PharmaGo
 * @file apps/mobile/App.tsx
 */
const App = () => {
  // TODO [Fase 1]: Implementar um ErrorBoundary global para capturar erros de UI.
  // Integrar com serviços de monitoramento de performance (Datadog RUM / New Relic Mobile)
  // para relatórios de falhas em produção, essencial para resiliência e auditoria.
  // Exemplo: <ErrorBoundary fallback={ErrorFallbackComponent}>...</ErrorBoundary>

  return (
    // `SafeAreaProvider` garante que o conteúdo da aplicação respeite áreas do sistema operacional
    // como entalhes, barras de status e gestos, crucial para uma UX consistente.
    <SafeAreaProvider>
      {/* `Provider` do Redux Toolkit para disponibilizar a store global para toda a aplicação. */}
      {/* Permite o gerenciamento de estado complexo e o cache de dados via RTK Query. */}
      <Provider store={store}>
        {/* `ThemeProvider` injeta os tokens de design (cores, tipografia, espaçamento) do nosso
            sistema de design proprietário no contexto dos componentes, garantindo consistência visual. */}
        <ThemeProvider>
          {/* `StatusBar` controla a aparência da barra de status do dispositivo (hora, bateria, etc.).
              Configuração inicial para um estilo que se alinha à identidade visual do PharmaGo. */}
          <StatusBar barStyle="light-content" backgroundColor={APP_PRIMARY_COLOR} />

          {/* `NavigationContainer` gerencia o estado e o ciclo de vida da navegação da aplicação.
              É o invólucro fundamental para qualquer estrutura de navegação com React Navigation. */}
          <NavigationContainer>
            {/* `SafeAreaView` da `react-native-safe-area-context` é usada aqui para aplicar estilos
                ao fundo da área segura, garantindo que mesmo em regiões não navegáveis o fundo seja consistente. */}
            <SafeAreaView style={styles.container}>
              {/* `RootNavigator` é o componente que define o fluxo de navegação principal da aplicação.
                  Neste MVP, ele deve conter a lógica para a navegação inicial (e.g., onboarding, telas de boas-vindas). */}
              {/*
               * TODO [Fase 1]: Evoluir o RootNavigator para gerenciar condicionalmente:
               * {isAuthenticated ? <MainAppStack /> : <AuthStack />}
               * A decisão de qual stack renderizar deve ser baseada no estado de autenticação do usuário,
               * gerenciado pelo Redux (Auth Slice) e persistido de forma segura.
               * Processos de autenticação e gerenciamento de identidade devem seguir LGPD e ANVISA.
               */}
              <RootNavigator />
            </SafeAreaView>
          </NavigationContainer>
        </ThemeProvider>
      </Provider>
    </SafeAreaProvider>
  );
};

// Estilos básicos para o container principal da aplicação.
// As cores e outros atributos de estilo devem eventualmente ser derivados
// dos tokens do sistema de design definidos no `src/themes`.
const styles = StyleSheet.create({
  container: {
    flex: 1,
    // Uso de uma constante para a cor de fundo, alinhado com a centralização de configurações.
    backgroundColor: APP_BACKGROUND_COLOR,
  },
});

export default App;