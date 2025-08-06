import { useEffect, useState } from 'react';
import axios from 'axios';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';

const api = axios.create({ baseURL: 'http://localhost:8000' });

export default function App() {
  const [cities, setCities] = useState([]);

  useEffect(() => {
    api.get('/api/cities').then(r => setCities(r.data));
  }, []);

  return (
    <div style={{ padding: 20 }}>
      <h1>欧洲 18 城未来 5 天天气</h1>
      <table border="1" cellPadding="6" cellSpacing="0" style={{ width: '100%' }}>
        <thead>
          <tr>
            <th>城市</th>
            <th>国家</th>
            <th>未来 5 天趋势</th>
          </tr>
        </thead>
        <tbody>
          {cities.map(c => (
            <tr key={c.id}>
              <td>{c.name_zh}</td>
              <td>{c.country_zh}</td>
              <td style={{ width: 300 }}>
                <ResponsiveContainer width="100%" height={120}>
                  <LineChart data={c.forecast}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="date" fontSize={10} />
                    <YAxis fontSize={10} />
                    <Tooltip />
                    <Line type="monotone" dataKey="temp_avg" stroke="#007acc" strokeWidth={2} dot={false} />
                  </LineChart>
                </ResponsiveContainer>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
