import { describe, expect, it } from '@jest/globals';
import { render } from '@testing-library/react-native';

import HomeScreen from './index';

describe('HomeScreen', () => {
  it('shows the product name and foundation status', async () => {
    const { getByText } = await render(<HomeScreen />);

    expect(getByText('QuemPoupaMais')).toBeTruthy();
    expect(getByText('Fundação em andamento')).toBeTruthy();
    expect(getByText(/Esta tela é temporária/)).toBeTruthy();
  });
});
