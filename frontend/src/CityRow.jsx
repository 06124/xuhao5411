import { useEffect, useState } from 'react';
import axios from 'axios';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';

export default function CityRow({ city, trend, onDelete }) {
  return (
    <tr>
      <td>{city.name_zh}</td>
      <td>{city.country_zh}</td>
      <td>{city.temp_min}°C</td>
      <td>{city.temp_max}°C</td>
      <td>{city.temp_avg}°C</td>
      <td style={{ width: 240 }}>
        <ResponsiveContainer width="100%" height={120}>
          {trend.length ? (
            <LineChart data={trend}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="date" fontSize={10} />
              <YAxis fontSize={10} />
              <Tooltip />
              <Line type="monotone" dataKey="temp_avg" stroke="#007acc" strokeWidth={2} dot={false} />
            </LineChart>
          ) : (
            <div style={{ lineHeight: '120px', color: '#aaa' }}>无数据</div>
          )}
        </ResponsiveContainer>
      </td>
      <td>
        <button onClick={() => onDelete(city.id)}>删除</button>
      </td>
    </tr>
  );
}
