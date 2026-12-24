import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { colors } from '@/theme/colors';

export default function HomeScreen() {
  return (
    <SafeAreaView edges={['top']} style={styles.safeArea}>
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.eyebrow}>ECONOMIZAR EM GRUPO</Text>
        <Text style={styles.title}>QuemPoupaMais</Text>
        <Text style={styles.description}>
          Pequenos passos, metas compartilhadas e mais motivação para economizar.
        </Text>

        <View style={styles.statusCard}>
          <Text style={styles.cardEyebrow}>ESTADO DO PROJETO</Text>
          <Text style={styles.cardTitle}>Fundação em andamento</Text>
          <Text style={styles.cardDescription}>
            Estamos preparando a base técnica para grupos privados, desafios e registros financeiros
            seguros.
          </Text>
        </View>

        <Text style={styles.note}>
          Esta tela é temporária e serve apenas como ponto inicial do aplicativo. As funcionalidades
          serão implementadas por etapas e validadas com testes.
        </Text>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: colors.background,
  },
  content: {
    flexGrow: 1,
    justifyContent: 'center',
    paddingHorizontal: 24,
    paddingVertical: 48,
  },
  eyebrow: {
    color: colors.accent,
    fontSize: 12,
    fontWeight: '700',
    letterSpacing: 1.5,
    marginBottom: 12,
  },
  title: {
    color: colors.primary,
    fontSize: 36,
    fontWeight: '800',
    letterSpacing: -1,
  },
  description: {
    color: colors.textSecondary,
    fontSize: 16,
    lineHeight: 25,
    marginTop: 12,
    maxWidth: 420,
  },
  statusCard: {
    backgroundColor: colors.surface,
    borderColor: colors.border,
    borderRadius: 20,
    borderWidth: 1,
    marginTop: 36,
    padding: 24,
  },
  cardEyebrow: {
    color: colors.textSecondary,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.2,
  },
  cardTitle: {
    color: colors.primary,
    fontSize: 21,
    fontWeight: '700',
    marginTop: 12,
  },
  cardDescription: {
    color: colors.textSecondary,
    fontSize: 14,
    lineHeight: 22,
    marginTop: 8,
  },
  note: {
    color: colors.textSecondary,
    fontSize: 12,
    lineHeight: 19,
    marginTop: 24,
  },
});
