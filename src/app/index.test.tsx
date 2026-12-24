import { describe, expect, it } from '@jest/globals';
import { render, screen } from '@testing-library/react-native';

import HomeScreen from './index';

describe('HomeScreen', () => {
  it('shows the product name and foundation status', () => {
    render(<HomeScreen />);

    expect(screen.getByText('QuemPoupaMais')).toBeTruthy();
    expect(screen.getByText('Fundação em andamento')).toBeTruthy();
  });
});
