import { Image, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

export default function IAmRichScreen() {
  return (
    <SafeAreaView style={styles.screen}>
      <ScrollView contentContainerStyle={styles.content}>
        <Text accessibilityRole="header" style={styles.title}>I Am Rich</Text>
        <View style={styles.gemstoneFrame}>
          <View style={[styles.ring, styles.outerRing]} />
          <View style={[styles.ring, styles.innerRing]} />
          <Image
            accessible
            accessibilityLabel="Viên đá quý xanh cắt lục giác"
            source={require('../assets/images/teal-gem.png')}
            style={styles.gemstone}
            resizeMode="contain"
          />
        </View>
        <Text style={styles.caption}>Đá quý xanh</Text>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: {
    flex: 1,
    backgroundColor: '#F2F4EE',
  },
  content: {
    flexGrow: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 24,
    paddingVertical: 32,
    gap: 24,
  },
  title: {
    fontFamily: 'serif',
    fontSize: 54,
    color: '#112C29',
    textAlign: 'center',
  },
  gemstoneFrame: {
    width: '100%',
    maxWidth: 380,
    aspectRatio: 1,
    justifyContent: 'center',
    alignItems: 'center',
    borderRadius: 28,
    backgroundColor: '#102F30',
  },
  ring: {
    position: 'absolute',
    aspectRatio: 1,
    borderRadius: 999,
    borderWidth: StyleSheet.hairlineWidth,
    borderColor: '#628F8B',
  },
  outerRing: {
    width: '86%',
  },
  innerRing: {
    width: '75%',
  },
  gemstone: {
    width: '74%',
    height: '74%',
  },
  caption: {
    color: '#3C5D57',
    fontSize: 16,
    textAlign: 'center',
  },
});
