import { useEffect, useState } from 'react';
import axios from 'axios';
import { LineChart, Line, ResponsiveContainer } from 'recharts';

export default function TrendAll({ onSelect }) {
  const [cities, setCities] = useState([]);
  useEffect(() => { axios.get('/api/trend').then(setCities); }, []);

  return (
    <div style={{ padding: 20 }}>
      <h2>趋势总览</h2>
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 20 }}>
        {cities.map(c => (
          <div
            key={c.id}
            style={{
              width: 220, height: 130, border: '1px solid #aaa', borderRadius: 8,
              padding: 8, cursor: 'pointer'
            }}
            onClick={() => onSelect(c.id)}
            title={`点击查看 ${c.name_zh} 详情`}
          >
            <h4 style={{ margin: 0, fontSize: 14 }}>{c.name_zh}</h4>
            <ResponsiveContainer width="100%" height={90}>
              <LineChart data={c.data}>
                <Line type="monotone" dataKey="temp_avg" stroke="#007acc" strokeWidth={1} dot={false} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        ))}
      </div>
    </div>
  );
}
